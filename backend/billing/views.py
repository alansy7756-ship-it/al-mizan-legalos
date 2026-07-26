from rest_framework import viewsets, permissions, status
from rest_framework.response import Response
from rest_framework.decorators import action
from django.utils import timezone
from django.http import HttpResponse
from datetime import timedelta
from .models import Plan, Subscription, Invoice, Payment
from .serializers import PlanSerializer, SubscriptionSerializer, BillingInvoiceSerializer, PaymentSerializer, CreateSubscriptionSerializer
from notifications.services import send_whatsapp_message
from firms.models import Firm
from core.base_views import FirmScopedViewSet

class PlanViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Plan.objects.filter(is_active=True)
    serializer_class = PlanSerializer
    permission_classes = [permissions.AllowAny]

class SubscriptionViewSet(FirmScopedViewSet):
    serializer_class = SubscriptionSerializer
    permission_classes = [permissions.IsAuthenticated]

    @action(detail=False, methods=['post'])
    def subscribe(self, request):
        ser = CreateSubscriptionSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        plan = Plan.objects.get(id=ser.data['plan_id'])
        firm = request.user.firm
        if not firm:
            return Response({'detail': 'لا يوجد مكتب قانوني'}, status=400)

        duration_map = {'monthly': 30, 'yearly': 365, 'five_years': 1825}
        days = duration_map.get(plan.duration, 30)
        end_date = timezone.now() + timedelta(days=days)

        sub, created = Subscription.objects.update_or_create(
            firm=firm,
            defaults={
                'plan': plan,
                'start_date': timezone.now(),
                'end_date': end_date,
                'is_trial': False,
            }
        )
        firm.subscription = 'premium' if plan.duration != 'monthly' else 'basic'
        firm.max_users = plan.max_users
        firm.save()

        Invoice.objects.create(
            firm=firm,
            plan=plan,
            amount_yer=plan.price_yer,
            due_date=end_date,
            status='pending',
        )

        return Response(SubscriptionSerializer(sub).data)

class InvoiceViewSet(FirmScopedViewSet):
    serializer_class = BillingInvoiceSerializer
    permission_classes = [permissions.IsAuthenticated]

    @action(detail=True, methods=['get'])
    def download(self, request, pk=None):
        from .utils import generate_invoice_pdf
        invoice = self.get_object()
        pdf_bytes = generate_invoice_pdf(invoice)
        filename = f'invoice_{invoice.id}.pdf'
        response = HttpResponse(pdf_bytes, content_type='application/pdf')
        response['Content-Disposition'] = f'attachment; filename="{filename}"'
        return response

    @action(detail=True, methods=['post'])
    def send_whatsapp(self, request, pk=None):
        invoice = self.get_object()
        firm = invoice.firm
        phone = firm.phone
        if not phone:
            return Response(
                {'detail': 'رقم الهاتف غير مسجل للمكتب'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        message = (
            f"فاتورة اشتراك - {firm.name}\n"
            f"رقم الفاتورة: {invoice.id}\n"
            f"المبلغ: {invoice.amount_yer} ريال يمني\n"
            f"التاريخ: {timezone.localtime(invoice.created_at).strftime('%Y/%m/%d')}\n"
            f"الحالة: {invoice.get_status_display()}\n"
            f"شكراً لتعاملكم معنا."
        )
        success = send_whatsapp_message(phone, message)
        if success:
            return Response({'detail': 'تم إرسال رسالة واتساب بنجاح'})
        return Response(
            {'detail': 'فشل إرسال رسالة واتساب'},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR,
        )

class PaymentViewSet(FirmScopedViewSet):
    serializer_class = PaymentSerializer
    permission_classes = [permissions.IsAuthenticated]
