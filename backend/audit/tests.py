from django.test import TestCase
from django.urls import reverse
from rest_framework.test import APIClient
from django.contrib.auth import get_user_model
from firms.models import Firm
from audit.models import AuditLog

User = get_user_model()


class AuditLogCreationTest(TestCase):
    def setUp(self):
        self.firm = Firm.objects.create(name="مكتب التدقيق", subscription="premium")
        self.user = User.objects.create_user(
            username="audituser",
            email="audit@example.com",
            password="testpass123",
            role="engineer",
        )
        self.user.firm = self.firm
        self.user.save(update_fields=["firm"])

    def test_create_audit_log_directly(self):
        AuditLog.objects.create(
            firm=self.firm,
            user=self.user,
            action="create",
            model_name="Client",
            object_id=1,
            object_repr="عميل تجريبي",
            details={"created_fields": ["name", "phone"]},
        )
        self.assertEqual(AuditLog.objects.count(), 1)

    def test_audit_log_str_method(self):
        log = AuditLog.objects.create(
            firm=self.firm,
            user=self.user,
            action="update",
            model_name="Case",
            object_id=42,
            object_repr="قضية تجريبية",
        )
        expected = f"تعديل - Case#42 - {self.user}"
        self.assertEqual(str(log), expected)

    def test_audit_log_default_details(self):
        log = AuditLog.objects.create(
            firm=self.firm,
            user=self.user,
            action="delete",
            model_name="Task",
            object_id=7,
        )
        self.assertEqual(log.details, {})


class AuditLogListingTest(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.firm = Firm.objects.create(
            name="مكتب السجلات", subscription="basic"
        )
        self.user = User.objects.create_user(
            username="logviewer",
            email="logs@example.com",
            password="testpass123",
            role="lead_lawyer",
        )
        self.user.firm = self.firm
        self.user.save(update_fields=["firm"])

        for i in range(3):
            AuditLog.objects.create(
                firm=self.firm,
                user=self.user,
                action="create",
                model_name="Client",
                object_id=i + 1,
                object_repr=f"عميل رقم {i + 1}",
            )

    def test_list_logs_authenticated(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.get(reverse("auditlog-list"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["count"], 3)

    def test_list_logs_unauthenticated(self):
        response = self.client.get(reverse("auditlog-list"))
        self.assertEqual(response.status_code, 401)

    def test_filter_logs_by_model(self):
        AuditLog.objects.create(
            firm=self.firm, user=self.user, action="update",
            model_name="Case", object_id=99,
        )
        self.client.force_authenticate(user=self.user)
        response = self.client.get(
            reverse("auditlog-list"), {"model": "Client"}
        )
        self.assertEqual(response.data["count"], 3)

    def test_filter_logs_by_action(self):
        AuditLog.objects.create(
            firm=self.firm, user=self.user, action="update",
            model_name="Client", object_id=5,
        )
        self.client.force_authenticate(user=self.user)
        response = self.client.get(
            reverse("auditlog-list"), {"action": "update"}
        )
        self.assertEqual(response.data["count"], 1)

    def test_audit_log_isolation_other_firm(self):
        other_firm = Firm.objects.create(
            name="مكتب آخر", subscription="free"
        )
        other_user = User.objects.create_user(
            username="otherlog", email="otherlog@test.com",
            password="testpass123",
        )
        other_user.firm = other_firm
        other_user.save(update_fields=["firm"])

        AuditLog.objects.create(
            firm=other_firm, user=other_user, action="create",
            model_name="Client", object_id=100,
        )
        self.client.force_authenticate(user=self.user)
        response = self.client.get(reverse("auditlog-list"))
        for log in response.data["results"]:
            self.assertNotIn("مكتب آخر", str(log))

    def test_audit_log_has_expected_fields(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.get(reverse("auditlog-list"))
        self.assertEqual(response.status_code, 200)
        if response.data["count"] > 0:
            log = response.data["results"][0]
            self.assertIn("id", log)
            self.assertIn("action", log)
            self.assertIn("model_name", log)
            self.assertIn("object_id", log)
            self.assertIn("user_name", log)
            self.assertIn("user_email", log)
            self.assertIn("action_display", log)
            self.assertIn("created_at", log)
