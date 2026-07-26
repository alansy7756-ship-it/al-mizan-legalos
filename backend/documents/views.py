import tempfile
import os

from django.http import FileResponse
from rest_framework import permissions, status
from rest_framework.response import Response
from rest_framework.decorators import action
from core.base_views import FirmScopedViewSet
from .models import Document
from .serializers import DocumentSerializer
from .signature_utils import sign_document, verify_signature
from .ocr_utils import extract_text_from_image

class DocumentViewSet(FirmScopedViewSet):
    model = Document
    serializer_class = DocumentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(firm=user.firm)
        case = self.request.query_params.get('case')
        client = self.request.query_params.get('client')
        if case:
            qs = qs.filter(case_id=case)
        if client:
            qs = qs.filter(client_id=client)
        return qs

    def perform_create(self, serializer):
        user = self.request.user
        if not getattr(user, 'firm', None):
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied('لا يمكن إنشاء بيانات بدون ربط حسابك بمكتب محاماة معتمد.')
        from billing.utils import check_firm_limit
        allowed, error_msg = check_firm_limit(user.firm, 'storage_mb')
        if not allowed:
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied(error_msg)
        serializer.save(uploaded_by=user, firm=user.firm)

    @action(detail=True, methods=['get'])
    def download(self, request, pk=None):
        document = self.get_object()
        if not document.file:
            return Response({'error': 'لا يوجد ملف'}, status=404)
        return FileResponse(document.file.open('rb'), as_attachment=True, filename=document.file.name.split('/')[-1])

    @action(detail=True, methods=['post'])
    def sign(self, request, pk=None):
        document = self.get_object()
        signature = sign_document(document, request.user)
        return Response({
            'document_id': document.id,
            'signed_by': request.user.id,
            'signature': signature,
            'message': 'Document signed successfully',
        })

    @action(detail=True, methods=['post'])
    def verify(self, request, pk=None):
        document = self.get_object()
        signature = request.data.get('signature')
        user_id = request.data.get('user_id')
        if not signature or not user_id:
            return Response({'error': 'signature and user_id are required'}, status=400)
        from django.contrib.auth import get_user_model
        User = get_user_model()
        try:
            user = User.objects.get(id=user_id)
        except User.DoesNotExist:
            return Response({'error': 'User not found'}, status=404)
        valid = verify_signature(document, signature, user)
        return Response({
            'document_id': document.id,
            'user_id': user_id,
            'valid': valid,
        })

    @action(detail=True, methods=['get'])
    def signatures(self, request, pk=None):
        document = self.get_object()
        return Response({
            'document_id': document.id,
            'signatures': [],  # Extend with Signature model if needed
        })

    @action(detail=False, methods=['post'])
    def ocr(self, request):
        image_file = request.FILES.get('image')
        if not image_file:
            return Response({'error': 'الرجاء إرفاق صورة للمسح'}, status=status.HTTP_400_BAD_REQUEST)

        suffix = os.path.splitext(image_file.name)[1] or '.png'
        with tempfile.NamedTemporaryFile(suffix=suffix, delete=False) as tmp:
            for chunk in image_file.chunks():
                tmp.write(chunk)
            tmp_path = tmp.name

        try:
            result = extract_text_from_image(tmp_path)
            if not result['success']:
                return Response({'error': result['error']}, status=status.HTTP_400_BAD_REQUEST)
            return Response(result)
        finally:
            if os.path.exists(tmp_path):
                os.unlink(tmp_path)
