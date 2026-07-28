from django.test import TestCase
from django.urls import reverse
from rest_framework.test import APIClient
from django.contrib.auth import get_user_model
from firms.models import Firm
from billing.models import Plan, Subscription, Invoice, PaymentCode

User = get_user_model()


class PlanListTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.plan = Plan.objects.create(
            name="الباقة الشهرية",
            duration="monthly",
            price_yer=3000,
            max_users=5,
            max_clients=50,
            max_cases=100,
            max_storage_mb=500,
            is_active=True,
        )
        Plan.objects.create(
            name="الباقة السنوية",
            duration="yearly",
            price_yer=20000,
            max_users=15,
            max_clients=200,
            max_cases=500,
            max_storage_mb=2000,
            is_active=True,
        )

    def test_list_plans_unauthenticated(self):
        response = self.client.get(reverse("plan-list"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["count"], 2)

    def test_plan_detail(self):
        response = self.client.get(
            reverse("plan-detail", args=[self.plan.id])
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["name"], "الباقة الشهرية")
        self.assertEqual(float(response.data["price_yer"]), 3000.0)


class PaymentCodeGenerationTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.plan = Plan.objects.create(
            name="الباقة الشهرية",
            duration="monthly",
            price_yer=3000,
            max_users=5,
            max_clients=50,
            max_cases=100,
            max_storage_mb=500,
            is_active=True,
        )

    def test_generate_code_success(self):
        response = self.client.post(
            reverse("generate_code"),
            {"plan_id": self.plan.id, "phone": "777111111", "name": "عميل تجريبي",
             "payment_method": "jeel"},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertIn("payment_code", response.data)
        self.assertIn("amount_yer", response.data)
        self.assertEqual(response.data["amount_yer"], 3000)

    def test_generate_code_invalid_plan(self):
        response = self.client.post(
            reverse("generate_code"),
            {"plan_id": 9999, "phone": "777111111", "payment_method": "jeel"},
            format="json",
        )
        self.assertEqual(response.status_code, 404)

    def test_generate_code_invalid_method(self):
        response = self.client.post(
            reverse("generate_code"),
            {"plan_id": self.plan.id, "phone": "777111111",
             "payment_method": "invalid_method"},
            format="json",
        )
        self.assertEqual(response.status_code, 400)

    def test_check_payment_code_status(self):
        pc = PaymentCode.objects.create(
            code="12345678",
            plan=self.plan,
            amount_yer=3000,
            duration_days=30,
            customer_phone="777111111",
            payment_method="jeel",
            status="pending",
            expires_at="2099-12-31T23:59:59Z",
        )
        response = self.client.post(
            reverse("check_status"),
            {"code": pc.code},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["status"], "pending")

    def test_check_nonexistent_code(self):
        response = self.client.post(
            reverse("check_status"),
            {"code": "00000000"},
            format="json",
        )
        self.assertEqual(response.status_code, 404)

    def test_payment_methods_list(self):
        response = self.client.get(reverse("pay_methods"))
        self.assertEqual(response.status_code, 200)
        self.assertIn("methods", response.data)
        self.assertEqual(len(response.data["methods"]), 4)


class InvoiceCreationTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.firm = Firm.objects.create(
            name="مكتب الفواتير", subscription="free", max_users=5
        )
        self.user = User.objects.create_user(
            username="invoiceuser",
            email="invoice@example.com",
            password="testpass123",
            role="engineer",
        )
        self.user.firm = self.firm
        self.user.save(update_fields=["firm"])
        self.client.force_authenticate(user=self.user)
        self.plan = Plan.objects.create(
            name="الباقة الشهرية",
            duration="monthly",
            price_yer=3000,
            max_users=5,
            max_clients=50,
            max_cases=100,
            max_storage_mb=500,
            is_active=True,
        )

    def test_subscribe_creates_invoice(self):
        response = self.client.post(
            reverse("subscribe"),
            {"plan_id": self.plan.id},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertTrue(Invoice.objects.filter(firm=self.firm).exists())
        self.assertTrue(Subscription.objects.filter(firm=self.firm).exists())

    def test_subscribe_updates_firm_subscription(self):
        self.client.post(
            reverse("subscribe"),
            {"plan_id": self.plan.id},
            format="json",
        )
        self.firm.refresh_from_db()
        self.assertEqual(self.firm.subscription, "basic")

    def test_subscribe_without_firm(self):
        user_no_firm = User.objects.create_user(
            username="nofirm", email="nofirm@test.com", password="testpass123",
        )
        self.client.force_authenticate(user=user_no_firm)
        response = self.client.post(
            reverse("subscribe"),
            {"plan_id": self.plan.id},
            format="json",
        )
        self.assertEqual(response.status_code, 400)

    def test_invoice_list_authenticated(self):
        Invoice.objects.create(
            firm=self.firm, plan=self.plan, amount_yer=3000,
            status="pending", due_date="2099-12-31T23:59:59Z",
        )
        response = self.client.get(reverse("invoice-list"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["count"], 1)


class SubscriptionCheckTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.firm = Firm.objects.create(
            name="مكتب الاشتراك", subscription="basic", max_users=10
        )
        self.user = User.objects.create_user(
            username="subuser",
            email="sub@example.com",
            password="testpass123",
            role="engineer",
        )
        self.user.firm = self.firm
        self.user.save(update_fields=["firm"])
        self.client.force_authenticate(user=self.user)
        self.plan = Plan.objects.create(
            name="الباقة السنوية",
            duration="yearly",
            price_yer=20000,
            max_users=15,
            max_clients=200,
            max_cases=500,
            max_storage_mb=2000,
            is_active=True,
        )

    def test_subscription_list_empty(self):
        response = self.client.get(reverse("subscription-list"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["count"], 0)

    def test_subscription_created_after_subscribe(self):
        from django.utils import timezone
        from datetime import timedelta

        Subscription.objects.create(
            firm=self.firm,
            plan=self.plan,
            start_date=timezone.now(),
            end_date=timezone.now() + timedelta(days=365),
            is_trial=False,
        )
        response = self.client.get(reverse("subscription-list"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["count"], 1)

    def test_subscription_isolation_other_firm(self):
        other_firm = Firm.objects.create(
            name="مكتب آخر", subscription="free"
        )
        other_user = User.objects.create_user(
            username="othersub", email="other@test.com", password="testpass123",
        )
        other_user.firm = other_firm
        other_user.save(update_fields=["firm"])
        self.client.force_authenticate(user=other_user)

        response = self.client.get(reverse("subscription-list"))
        self.assertEqual(response.data["count"], 0)
