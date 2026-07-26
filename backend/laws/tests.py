from django.test import TestCase
from django.urls import reverse
from rest_framework.test import APIClient
from django.contrib.auth import get_user_model
from laws.models import Law, Article

User = get_user_model()


class LawTest(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.user = User.objects.create_user(
            username="lawtestuser",
            email="lawtest@example.com",
            password="testpass123",
        )
        cls.law = Law.objects.create(
            title="القانون المدني اليمني",
            law_number="14",
            year=2002,
            category="قوانين مدنية",
            description="القانون المدني اليمني",
        )
        Article.objects.create(
            law=cls.law,
            number="1",
            content="يسري هذا القانون على جميع المسائل",
            title="المادة الأولى",
        )

    def setUp(self):
        self.client = APIClient()
        self.client.force_authenticate(user=self.user)

    def test_law_list(self):
        response = self.client.get(reverse("law-list"))
        self.assertEqual(response.status_code, 200)
        self.assertGreaterEqual(int(response.data["count"]), 1)

    def test_law_detail(self):
        response = self.client.get(reverse("law-detail", args=[self.law.id]))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["title"], "القانون المدني اليمني")
        self.assertEqual(response.data["law_number"], "14")

    def test_law_detail_includes_articles(self):
        response = self.client.get(reverse("law-detail", args=[self.law.id]))
        self.assertIn("articles", response.data)
        self.assertEqual(len(response.data["articles"]), 1)
        self.assertEqual(response.data["articles"][0]["number"], "1")

    def test_law_list_unauthenticated(self):
        self.client.force_authenticate(user=None)
        response = self.client.get(reverse("law-list"))
        self.assertEqual(response.status_code, 401)

    def test_law_list_returns_results_array(self):
        response = self.client.get(reverse("law-list"))
        self.assertIn("results", response.data)
        self.assertIsInstance(response.data["results"], list)


class ArticleTest(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.user = User.objects.create_user(
            username="articletestuser",
            email="articletest@example.com",
            password="testpass123",
        )
        cls.law = Law.objects.create(
            title="قانون العقوبات",
            law_number="12",
            year=1994,
            category="قوانين جزائية",
        )
        cls.article1 = Article.objects.create(
            law=cls.law, number="1",
            content="لا جريمة ولا عقوبة إلا بنص",
        )
        Article.objects.create(
            law=cls.law, number="2",
            content="تسري أحكام هذا القانون",
        )

    def setUp(self):
        self.client = APIClient()
        self.client.force_authenticate(user=self.user)

    def test_article_list(self):
        response = self.client.get(reverse("article-list"))
        self.assertEqual(response.status_code, 200)
        self.assertGreaterEqual(response.data["count"], 2)

    def test_article_list_returns_results(self):
        response = self.client.get(reverse("article-list"))
        self.assertIn("results", response.data)

    def test_article_detail(self):
        response = self.client.get(
            reverse("article-detail", args=[self.article1.id])
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["number"], "1")


class LawSearchTest(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.user = User.objects.create_user(
            username="searchtestuser",
            email="searchtest@example.com",
            password="testpass123",
        )
        cls.law = Law.objects.create(
            title="قانون العمل اليمني",
            law_number="5",
            year=1995,
            category="قوانين اجتماعية",
        )
        Article.objects.create(
            law=cls.law, number="1",
            content="يسري هذا القانون على جميع العمال",
        )
        Article.objects.create(
            law=cls.law, number="2",
            content="ساعات العمل العادية ثماني ساعات",
        )
        Law.objects.create(
            title="قانون التجارة",
            law_number="32",
            year=1991,
            category="قوانين تجارية",
        )

    def setUp(self):
        self.client = APIClient()
        self.client.force_authenticate(user=self.user)

    def test_law_list_returns_all_laws(self):
        response = self.client.get(reverse("law-list"))
        self.assertEqual(response.status_code, 200)
        titles = [item["title"] for item in response.data["results"]]
        self.assertIn("قانون العمل اليمني", titles)
        self.assertIn("قانون التجارة", titles)

    def test_law_list_pagination(self):
        response = self.client.get(reverse("law-list"))
        self.assertIn("count", response.data)
        self.assertEqual(response.data["count"], 2)
