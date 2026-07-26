from django.contrib import admin
from .models import Plan, Subscription, Invoice, Payment, PaymentCode

@admin.register(Plan)
class PlanAdmin(admin.ModelAdmin):
    list_display = ['name', 'duration', 'price_yer', 'max_users', 'is_active']
    list_editable = ['is_active']

@admin.register(Subscription)
class SubscriptionAdmin(admin.ModelAdmin):
    list_display = ['firm', 'plan', 'start_date', 'end_date', 'is_trial', 'is_expired']
    list_filter = ['is_trial', 'plan']

@admin.register(Invoice)
class InvoiceAdmin(admin.ModelAdmin):
    list_display = ['firm', 'amount_yer', 'status', 'due_date', 'paid_at']
    list_filter = ['status']

@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = ['firm', 'amount_yer', 'method', 'is_confirmed', 'created_at']
    list_filter = ['method', 'is_confirmed']

@admin.register(PaymentCode)
class PaymentCodeAdmin(admin.ModelAdmin):
    list_display = ['code', 'customer_name', 'customer_phone', 'amount_yer', 'payment_method', 'status', 'created_at']
    list_filter = ['status', 'payment_method']
    search_fields = ['code', 'customer_name', 'customer_phone']
    actions = ['activate_payment']

    def activate_payment(self, request, queryset):
        from .payment_views import AdminPaymentControlViewSet
        for pc in queryset.filter(status='pending'):
            from django.test import RequestFactory
            rf = RequestFactory()
            req = rf.post('/admin/confirm/', {'code_id': pc.id})
            req.user = request.user
            view = AdminPaymentControlViewSet.as_view({'post': 'confirm'})
            response = view(req)
            if response.status_code == 200:
                self.message_user(request, f'تم تفعيل رمز {pc.code}')
            else:
                self.message_user(request, f'فشل تفعيل {pc.code}: {response.data}')
    activate_payment.short_description = 'تفعيل الدفع للرموز المحددة'
