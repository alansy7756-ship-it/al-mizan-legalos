from rest_framework import permissions, status
from rest_framework.exceptions import PermissionDenied
from rest_framework.response import Response
from core.base_views import FirmScopedViewSet
from .models import Invoice, InvoiceItem
from .serializers import InvoiceSerializer, InvoiceWriteSerializer, InvoiceItemSerializer

class InvoiceViewSet(FirmScopedViewSet):
    model = Invoice
    serializer_class = InvoiceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _optimize_queryset(self, qs):
        return qs.select_related('client', 'case', 'created_by').prefetch_related('items')

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(firm=user.firm)
        client = self.request.query_params.get('client')
        case = self.request.query_params.get('case')
        status = self.request.query_params.get('status')
        if client:
            qs = qs.filter(client_id=client)
        if case:
            qs = qs.filter(case_id=case)
        if status:
            qs = qs.filter(status=status)
        return qs

    def get_serializer_class(self):
        if self.action in ('create', 'update', 'partial_update'):
            return InvoiceWriteSerializer
        return InvoiceSerializer

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        instance = serializer.save(firm=request.user.firm, created_by=request.user)
        read_serializer = InvoiceSerializer(instance, context=self.get_serializer_context())
        return Response(read_serializer.data, status=status.HTTP_201_CREATED)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        instance = self.get_object()
        serializer = self.get_serializer(instance, data=request.data, partial=partial)
        serializer.is_valid(raise_exception=True)
        instance = serializer.save()
        read_serializer = InvoiceSerializer(instance, context=self.get_serializer_context())
        return Response(read_serializer.data)

class InvoiceItemViewSet(FirmScopedViewSet):
    model = InvoiceItem
    serializer_class = InvoiceItemSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(invoice__firm=user.firm)
        invoice = self.request.query_params.get('invoice')
        if invoice:
            qs = qs.filter(invoice_id=invoice)
        return qs

    def perform_create(self, serializer):
        user = self.request.user
        invoice_id = self.request.data.get('invoice') or serializer.validated_data.get('invoice')
        if invoice_id:
            try:
                invoice = Invoice.objects.get(id=invoice_id, firm=user.firm)
            except Invoice.DoesNotExist:
                raise PermissionDenied('الفاتورة غير موجودة في مكتبك')
        serializer.save()
