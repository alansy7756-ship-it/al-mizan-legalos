import os, django, tempfile, io
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.test import TestCase, override_settings
from django.core.files.uploadedfile import SimpleUploadedFile
from django.conf import settings
from accounts.models import User
from firms.models import Firm
from documents.models import Document

class DocumentUploadTest(TestCase):
    def setUp(self):
        self.firm = Firm.objects.create(name="مكتب اختبار", subscription="premium")
        self.user = User.objects.create_user(
            email="test@test.ye", password="test2026",
            username="test", name="مستخدم اختبار",
            firm=self.firm
        )
        self.client.force_authenticate(user=self.user)

    def test_upload_document(self):
        content = "هذا محتوى مستند اختبار - نظام الميزان القانوني".encode('utf-8')
        uploaded = SimpleUploadedFile("test_doc.pdf", content, content_type="application/pdf")

        response = self.client.post("/api/v1/documents/", {
            "title": "مستند اختبار",
            "file": uploaded,
            "notes": "اختبار رفع ملف"
        }, format="multipart")

        self.assertEqual(response.status_code, 201)
        self.assertIn("id", response.data)
        doc_id = response.data["id"]

        doc = Document.objects.get(id=doc_id)
        self.assertEqual(doc.firm, self.firm)
        self.assertEqual(doc.uploaded_by, self.user)
        self.assertTrue(doc.file.name.endswith(".pdf"))

        file_path = os.path.join(settings.MEDIA_ROOT, doc.file.name)
        self.assertTrue(os.path.exists(file_path), f"File not found: {file_path}")
        with open(file_path, "rb") as f:
            self.assertEqual(f.read(), content)

        print(f"  [PASS] Document #{doc_id} uploaded successfully")
        print(f"  [PASS] File path: {doc.file.name}")
        print(f"  [PASS] Firm: {doc.firm.name}")
        print(f"  [PASS] Uploaded by: {doc.uploaded_by.email}")

        doc.file.delete(save=False)

    def test_isolation(self):
        firm2 = Firm.objects.create(name="مكتب آخر", subscription="basic")
        user2 = User.objects.create_user(
            email="other@test.ye", password="test2026",
            username="other", name="مستخدم آخر",
            firm=firm2
        )
        Document.objects.create(
            firm=firm2, title="مستند الآخرين", uploaded_by=user2
        )

        self.client.force_authenticate(user=self.user)
        response = self.client.get("/api/v1/documents/")
        self.assertEqual(len(response.data["results"]), 0)
        print("  [PASS] Document isolation: firm sees only own documents")

    def test_unauthorized(self):
        self.client.logout()
        response = self.client.get("/api/v1/documents/")
        self.assertEqual(response.status_code, 403)
        print("  [PASS] Unauthorized access rejected")

print("\n=== رفع المستندات - اختبار ===")
t = DocumentUploadTest()
t.setUp()
t.test_upload_document()
t.test_isolation()
t.test_unauthorized()
print("\n=== جميع اختبارات المستندات ناجحة ===")
