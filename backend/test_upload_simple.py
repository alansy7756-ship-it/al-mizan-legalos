import os, sys, django, tempfile
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
django.setup()

from django.conf import settings
from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework.test import APIClient
from accounts.models import User
from firms.models import Firm
from documents.models import Document

# تنظيف بيانات سابقة
User.objects.filter(email__startswith="test_upload").delete()
Firm.objects.filter(name__startswith="مكتب اختبار المستندات").delete()

class UploadTests:
    def setUp(self):
        import uuid
        uid = uuid.uuid4().hex[:6]
        self.firm = Firm.objects.create(name=f"مكتب اختبار المستندات {uid}", subscription="premium")
        self.user = User.objects.create_user(
            email=f"test_upload_{uid}@test.ye", password="test2026",
            username=f"uploadtest_{uid}", first_name="مستخدم", last_name="تجريبي",
            firm=self.firm
        )
        self.client = APIClient()
        self.client.force_authenticate(user=self.user)
        self.uid = uid

    def test_upload_and_download(self):
        content = "محتوى مستند اختبار - نظام الميزان القانوني".encode("utf-8")
        uploaded = SimpleUploadedFile("test_doc.pdf", content, content_type="application/pdf")
        resp = self.client.post("/api/v1/documents/", {
            "title": "مستند اختبار",
            "file": uploaded,
            "notes": "اختبار رفع"
        }, format="multipart")
        assert resp.status_code == 201, f"Expected 201, got {resp.status_code}: {resp.data}"
        doc_id = resp.data["id"]

        doc = Document.objects.get(id=doc_id)
        assert doc.firm == self.firm
        assert doc.uploaded_by == self.user

        file_path = os.path.join(settings.MEDIA_ROOT, doc.file.name)
        assert os.path.exists(file_path), f"File not found: {file_path}"
        with open(file_path, "rb") as f:
            assert f.read() == content

        print(f"  [PASS] Document #{doc_id} uploaded: {doc.title}")
        print(f"  [PASS] File stored at: {doc.file.name}")

        resp_get = self.client.get(f"/api/v1/documents/{doc_id}/")
        assert resp_get.status_code == 200
        print(f"  [PASS] Document retrieved via API")

        doc.file.delete(save=False)

    def test_isolation(self):
        uid2 = "iso_" + self.uid
        firm2 = Firm.objects.create(name=f"مكتب آخر للمستندات {uid2}", subscription="basic")
        user2 = User.objects.create_user(
            email=f"other_{uid2}@test.ye", password="test2026",
            username=f"other_{uid2}", first_name="مستخدم", last_name="آخر",
            firm=firm2
        )
        Document.objects.create(firm=firm2, title="مستند الآخرين", uploaded_by=user2)
        resp = self.client.get("/api/v1/documents/")
        assert len(resp.data["results"]) == 0, f"Expected 0, got {len(resp.data['results'])}"
        print("  [PASS] Firm isolation: each firm sees only own documents")

t = UploadTests()
t.setUp()
print("\n=== اختبار رفع المستندات ===")
t.test_isolation()
t.test_upload_and_download()
print("\n=== جميع اختبارات المستندات ناجحة! ===")
