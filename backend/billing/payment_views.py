from django.utils import timezone
from rest_framework import viewsets, permissions, status
from rest_framework.response import Response
from rest_framework.decorators import action, permission_classes
from rest_framework.permissions import IsAdminUser, IsAuthenticated
from django.conf import settings
from .models import Plan, Invoice, Payment, PaymentCode, Subscription
from .serializers import BillingInvoiceSerializer, PaymentSerializer
from datetime import timedelta

class YemeniPaymentViewSet(viewsets.ViewSet):
    permission_classes = [permissions.AllowAny]

    @action(detail=False, methods=['post'])
    def generate_code(self, request):
        """الخطوة 1: المستخدم يدخل رقم جواله والخطة ويختار وسيلة دفع -> يحصل على رمز دفع"""
        plan_id = request.data.get('plan_id')
        phone = request.data.get('phone', '')
        name = request.data.get('name', '')
        method = request.data.get('payment_method', 'jeel')

        if method not in ['jeel', 'geep', 'karimi', 'fulousk']:
            return Response({'detail': 'وسيلة دفع غير صالحة'}, status=400)
        try:
            plan = Plan.objects.get(id=plan_id, is_active=True)
        except Plan.DoesNotExist:
            return Response({'detail': 'الخطة غير موجودة'}, status=404)

        duration_map = {'monthly': 30, 'yearly': 365, 'five_years': 1825}
        days = duration_map.get(plan.duration, 30)

        code = PaymentCode.generate_code()
        payment_code = PaymentCode.objects.create(
            code=code,
            plan=plan,
            amount_yer=plan.price_yer,
            duration_days=days,
            customer_phone=phone,
            customer_name=name,
            payment_method=method,
            expires_at=timezone.now() + timedelta(hours=48),
            max_users=plan.max_users,
        )

        return Response({
            'payment_code': code,
            'amount_yer': plan.price_yer,
            'plan_name': plan.name,
            'plan_duration': plan.get_duration_display(),
            'payment_method': payment_code.get_payment_method_display(),
            'expires_at': payment_code.expires_at,
            'whatsapp_number': '771027922',
            'instructions': (
                f"1. أرسل مبلغ {plan.price_yer} ريال عبر {payment_code.get_payment_method_display()}\n"
                f"2. أرسل رمز الدفع <b>{code}</b> مع اسمك ورقم جوالك عبر واتساب إلى 771027922\n"
                "3. سيتم تفعيل اشتراكك فور تأكيد الدفع"
            ),
        })

    @action(detail=False, methods=['post'])
    def check_status(self, request):
        """الخطوة 2: المستخدم يتحقق من حالة رمز الدفع"""
        code = request.data.get('code')
        phone = request.data.get('phone', '')
        try:
            pc = PaymentCode.objects.select_related('plan').get(code=code)
        except PaymentCode.DoesNotExist:
            return Response({'detail': 'رمز غير صحيح'}, status=404)

        if phone and pc.customer_phone and pc.customer_phone != phone:
            return Response({'detail': 'البيانات غير متطابقة'}, status=403)

        if pc.is_expired and pc.status == 'pending':
            return Response({'status': 'expired', 'detail': 'انتهت صلاحية رمز الدفع'})

        response_data = {
            'status': pc.status,
            'code': pc.code,
            'amount_yer': pc.amount_yer,
            'plan_name': pc.plan.name if pc.plan else '',
            'payment_method': pc.get_payment_method_display(),
        }
        if pc.status == 'activated':
            response_data['login_url'] = '/login'
        return Response(response_data)

    @action(detail=False, methods=['post'])
    def resend_code(self, request):
        """إعادة إرسال رمز الدفع عبر واتساب (محاكاة)"""
        code = request.data.get('code')
        try:
            pc = PaymentCode.objects.get(code=code)
        except PaymentCode.DoesNotExist:
            return Response({'detail': 'رمز غير صحيح'}, status=404)
        return Response({
            'detail': 'تم إعادة إرسال رمز الدفع. تواصل معنا على 771027922',
            'code': pc.code,
            'amount_yer': pc.amount_yer,
        })

    @action(detail=False, methods=['get'])
    def methods(self, request):
        """قائمة وسائل الدفع المتاحة"""
        return Response({
            'methods': [
                {'id': 'jeel', 'name': 'جوالي', 'icon': '📱'},
                {'id': 'geep', 'name': 'جيب', 'icon': '💳'},
                {'id': 'karimi', 'name': 'الكريمي', 'icon': '🏦'},
                {'id': 'fulousk', 'name': 'فلوسك', 'icon': '💰'},
            ],
            'whatsapp': '771027922',
        })

class AdminPaymentControlViewSet(viewsets.ViewSet):
    permission_classes = [IsAdminUser]

    @action(detail=False, methods=['get'])
    def pending(self, request):
        """المشرف: عرض رموز الدفع المعلقة"""
        codes = PaymentCode.objects.filter(status='pending').select_related('plan')
        data = [{
            'id': c.id,
            'code': c.code,
            'amount_yer': c.amount_yer,
            'plan_name': c.plan.name if c.plan else '',
            'duration_days': c.duration_days,
            'customer_name': c.customer_name,
            'customer_phone': c.customer_phone,
            'payment_method': c.get_payment_method_display(),
            'created_at': c.created_at,
            'expires_at': c.expires_at,
        } for c in codes]
        return Response(data)

    @action(detail=False, methods=['post'])
    def confirm(self, request):
        """المشرف: تأكيد استلام الدفع وتفعيل الاشتراك وإنشاء حساب للمكتب"""
        code_id = request.data.get('code_id')
        try:
            pc = PaymentCode.objects.get(id=code_id, status='pending')
        except PaymentCode.DoesNotExist:
            return Response({'detail': 'رمز الدفع غير موجود أو تم تفعيله مسبقاً'}, status=404)

        from firms.models import Firm
        from accounts.models import User

        if pc.firm:
            firm = pc.firm
        else:
            firm_name = pc.customer_name or f"مكتب {pc.code}"
            firm = Firm.objects.create(
                name=firm_name,
                phone=pc.customer_phone,
                is_active=True,
            )

        if not User.objects.filter(firm=firm).exists():
            import random, string
            raw_password = ''.join(random.choices(string.ascii_letters + string.digits, k=10))
            admin_user = User.objects.create_user(
                username=f"{pc.code}@mizan.ye",
                email=f"{pc.code}@mizan.ye",
                password=raw_password,
            )
            admin_user.first_name = pc.customer_name or firm_name
            admin_user.phone = pc.customer_phone
            admin_user.firm = firm
            admin_user.role = 'lead_lawyer'
            admin_user.save(update_fields=['first_name', 'phone', 'firm', 'role'])
            login_credentials = {
                'email': admin_user.email,
                'password': raw_password,
            }
        else:
            login_credentials = None

        end_date = timezone.now() + timedelta(days=pc.duration_days)
        sub, created = Subscription.objects.update_or_create(
            firm=firm,
            defaults={
                'plan': pc.plan,
                'start_date': timezone.now(),
                'end_date': end_date,
                'is_trial': False,
            }
        )

        invoice = Invoice.objects.create(
            firm=firm,
            plan=pc.plan,
            amount_yer=pc.amount_yer,
            status='paid',
            due_date=timezone.now(),
            paid_at=timezone.now(),
        )

        Payment.objects.create(
            invoice=invoice,
            firm=firm,
            amount_yer=pc.amount_yer,
            method=pc.payment_method,
            transaction_id=pc.code,
            is_confirmed=True,
            confirmed_by=request.user,
            notes=f"تفعيل عبر رمز {pc.code}",
        )

        pc.status = 'activated'
        pc.paid_at = timezone.now()
        pc.activated_at = timezone.now()
        pc.firm = firm
        pc.save()

        return Response({
            'detail': 'تم تفعيل الاشتراك بنجاح',
            'firm_id': firm.id,
            'firm_name': firm.name,
            'subscription_end': end_date,
            'login_credentials': login_credentials,
        })

    @action(detail=False, methods=['post'])
    def reject(self, request):
        """المشرف: رفض رمز الدفع"""
        code_id = request.data.get('code_id')
        reason = request.data.get('reason', '')
        try:
            pc = PaymentCode.objects.get(id=code_id, status='pending')
        except PaymentCode.DoesNotExist:
            return Response({'detail': 'رمز الدفع غير موجود'}, status=404)
        pc.status = 'cancelled'
        pc.save()
        return Response({'detail': 'تم إلغاء رمز الدفع', 'reason': reason})

class PaymentIntegrationViewSet(viewsets.ViewSet):
    permission_classes = [permissions.IsAuthenticated]

    @action(detail=False, methods=['post'])
    def paypal_create(self, request):
        invoice_id = request.data.get('invoice_id')
        try:
            invoice = Invoice.objects.get(id=invoice_id, firm=request.user.firm, status='pending')
        except Invoice.DoesNotExist:
            return Response({'detail': 'الفاتورة غير موجودة'}, status=404)
        return Response({
            'paypal_url': f'https://www.paypal.com/checkout?amount={invoice.amount_yer}',
            'invoice_id': invoice.id,
            'amount_yer': invoice.amount_yer,
        })

    @action(detail=False, methods=['post'])
    def paypal_confirm(self, request):
        invoice_id = request.data.get('invoice_id')
        transaction_id = request.data.get('transaction_id')
        try:
            invoice = Invoice.objects.get(id=invoice_id, firm=request.user.firm)
        except Invoice.DoesNotExist:
            return Response({'detail': 'الفاتورة غير موجودة'}, status=404)
        invoice.status = 'paid'
        invoice.paid_at = timezone.now()
        invoice.save()
        Payment.objects.create(
            invoice=invoice,
            firm=request.user.firm,
            amount_yer=invoice.amount_yer,
            method='paypal',
            transaction_id=transaction_id,
            is_confirmed=True,
        )
        return Response({'status': 'paid', 'invoice_id': invoice.id})

    @action(detail=False, methods=['get'])
    def bank_info(self, request):
        return Response({
            'bank_name': 'البنك المركزي اليمني',
            'account_name': 'الميزان القانوني',
            'account_number': 'XXX-XXXX-XXXX',
            'iban': 'YEXX XXXX XXXX XXXX XXXX',
        })
