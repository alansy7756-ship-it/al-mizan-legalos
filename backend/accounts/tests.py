from django.test import TestCase
from django.urls import reverse
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import get_user_model
from firms.models import Firm

User = get_user_model()


class RegisterUserTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.url = reverse("register")
        self.valid_payload = {
            "email": "newuser@example.com",
            "password": "StrongPass1",
            "password2": "StrongPass1",
            "first_name": "جديد",
            "last_name": "مستخدم",
            "role": "engineer",
            "phone": "777111111",
        }

    def test_register_success(self):
        response = self.client.post(self.url, self.valid_payload, format="json")
        self.assertEqual(response.status_code, 201)
        self.assertIn("access", response.data)
        self.assertIn("refresh", response.data)
        self.assertIn("user", response.data)
        self.assertEqual(response.data["user"]["email"], "newuser@example.com")

    def test_register_password_mismatch(self):
        payload = {**self.valid_payload, "password2": "DifferentPass1"}
        response = self.client.post(self.url, payload, format="json")
        self.assertEqual(response.status_code, 400)

    def test_register_missing_password(self):
        payload = {k: v for k, v in self.valid_payload.items() if k != "password"}
        response = self.client.post(self.url, payload, format="json")
        self.assertEqual(response.status_code, 400)

    def test_register_duplicate_email(self):
        User.objects.create_user(
            username="existing",
            email="newuser@example.com",
            password="SomePass1",
        )
        response = self.client.post(self.url, self.valid_payload, format="json")
        # Email is not unique on the User model, so duplicate is allowed
        self.assertEqual(response.status_code, 201)

    def test_register_generates_username_from_email(self):
        payload = {**self.valid_payload, "email": "nousername@test.com"}
        if "username" in payload:
            del payload["username"]
        response = self.client.post(self.url, payload, format="json")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.data["user"]["username"], "nousername")


class LoginUserTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.url = reverse("login")
        self.firm = Firm.objects.create(name="مكتب تجريبي", subscription="premium")
        self.user = User.objects.create_user(
            username="loginuser",
            email="login@example.com",
            password="CorrectPass1",
            role="engineer",
        )
        self.user.firm = self.firm
        self.user.save(update_fields=["firm"])

    def test_login_success(self):
        response = self.client.post(
            self.url,
            {"email": "login@example.com", "password": "CorrectPass1"},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertIn("access", response.data)
        self.assertIn("refresh", response.data)
        self.assertIn("user", response.data)
        self.assertEqual(response.data["user"]["email"], "login@example.com")

    def test_login_wrong_password(self):
        response = self.client.post(
            self.url,
            {"email": "login@example.com", "password": "WrongPass1"},
            format="json",
        )
        self.assertEqual(response.status_code, 401)

    def test_login_nonexistent_email(self):
        response = self.client.post(
            self.url,
            {"email": "nobody@example.com", "password": "SomePass1"},
            format="json",
        )
        self.assertEqual(response.status_code, 401)

    def test_login_returns_firm_data(self):
        response = self.client.post(
            self.url,
            {"email": "login@example.com", "password": "CorrectPass1"},
            format="json",
        )
        self.assertIn("firms", response.data)


class JWTRefreshTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.user = User.objects.create_user(
            username="refreshuser",
            email="refresh@example.com",
            password="testpass123",
        )

    def test_token_refresh(self):
        refresh = RefreshToken.for_user(self.user)
        from rest_framework_simplejwt.views import TokenRefreshView
        from rest_framework.test import APIRequestFactory

        factory = APIRequestFactory()
        request = factory.post(
            "/api/token/refresh/", {"refresh": str(refresh)}, format="json"
        )
        view = TokenRefreshView.as_view()
        response = view(request)
        self.assertEqual(response.status_code, 200)
        self.assertIn("access", response.data)

    def test_refresh_with_invalid_token(self):
        from rest_framework_simplejwt.views import TokenRefreshView
        from rest_framework.test import APIRequestFactory

        factory = APIRequestFactory()
        request = factory.post(
            "/api/token/refresh/", {"refresh": "invalidtoken"}, format="json"
        )
        view = TokenRefreshView.as_view()
        response = view(request)
        self.assertEqual(response.status_code, 401)


class UserProfileTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.firm = Firm.objects.create(name="مكتب الملف الشخصي", subscription="basic")
        self.user = User.objects.create_user(
            username="profileuser",
            email="profile@example.com",
            password="testpass123",
            role="lead_lawyer",
            first_name="الملف",
            last_name="الشخصي",
        )
        self.user.firm = self.firm
        self.user.save(update_fields=["firm"])

    def test_get_profile_authenticated(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.get(reverse("user-me"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["email"], "profile@example.com")
        self.assertEqual(response.data["role"], "lead_lawyer")

    def test_get_profile_unauthenticated(self):
        response = self.client.get(reverse("user-me"))
        self.assertEqual(response.status_code, 401)

    def test_get_profile_returns_firm_info(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.get(reverse("user-me"))
        self.assertIn("firm_id", response.data)
        self.assertIn("firm_name", response.data)


class LogoutTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.user = User.objects.create_user(
            username="logoutuser",
            email="logout@example.com",
            password="testpass123",
        )

    def test_logout_authenticated(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.post(reverse("logout"))
        self.assertEqual(response.status_code, 200)

    def test_logout_unauthenticated(self):
        response = self.client.post(reverse("logout"))
        self.assertEqual(response.status_code, 401)
