from django.db import models
from django.conf import settings
from django.utils import timezone
from firms.models import Firm


class Plan(models.Model):
    DURATION_CHOICES = [
        ('monthly', 'شهري'),
        ('yearly', 'سنوي'),
        ('five_years', '5 سنوات'),
    ]
    name = models.CharField(max_length=100)
    duration = models.CharField(max_length=20, choices=DURATION_CHOICES)
    price_yer = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="سعر الباقة بالريال اليمني")
    max_users = models.IntegerField(default=5)
    max_clients = models.IntegerField(default=50)
    max_cases = models.IntegerField(default=100)
    max_storage_mb = models.IntegerField(default=500)
    description = models.TextField(blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['price_yer']

    def __str__(self):
        return f"{self.name} - {self.price_yer} ريال/{self.get_duration_display()}"


class Subscription(models.Model):
    firm = models.OneToOneField(Firm, on_delete=models.CASCADE, related_name='billing_subscription')
    plan = models.ForeignKey(Plan, on_delete=models.SET_NULL, null=True)
    start_date = models.DateTimeField(default=timezone.now)
    end_date = models.DateTimeField()
    is_trial = models.BooleanField(default=False)
    auto_renew = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    @property
    def is_expired(self):
        return timezone.now() > self.end_date

    @property
    def days_remaining(self):
        remaining = self.end_date - timezone.now()
        return max(0, remaining.days)

    def __str__(self):
        return f"{self.firm.name} - {self.plan}"


class Invoice(models.Model):
    STATUS_CHOICES = [
        ('pending', 'قيد الانتظار'),
        ('paid', 'مدفوع'),
        ('overdue', 'متأخر'),
        ('cancelled', 'ملغي'),
    ]
    firm = models.ForeignKey(Firm, on_delete=models.CASCADE, related_name='billing_invoices')
    plan = models.ForeignKey(Plan, on_delete=models.SET_NULL, null=True)
    amount_yer = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="المبلغ بالريال")
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    due_date = models.DateTimeField()
    paid_at = models.DateTimeField(null=True, blank=True)
    notes = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"فاتورة {self.firm.name} - {self.amount_yer} ريال"


class PaymentCode(models.Model):
    """رمز دفع فريد لكل عملية اشتراك عبر جوالي/جيب/الكريمي/فلوسك"""
    STATUS_CHOICES = [
        ('pending', 'بانتظار الدفع'),
        ('confirmed', 'تم التأكيد - قيد التفعيل'),
        ('activated', 'مفعل'),
        ('expired', 'منتهي'),
        ('cancelled', 'ملغي'),
    ]
    PAYMENT_METHODS = [
        ('jeel', 'جوالي'),
        ('geep', 'جيب'),
        ('karimi', 'الكريمي'),
        ('fulousk', 'فلوسك'),
    ]
    code = models.CharField(max_length=20, unique=True, verbose_name="رمز الدفع")
    plan = models.ForeignKey(Plan, on_delete=models.SET_NULL, null=True)
    amount_yer = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="المبلغ بالريال")
    duration_days = models.IntegerField(verbose_name="مدة الاشتراك بالأيام")
    customer_phone = models.CharField(max_length=20, blank=True, verbose_name="رقم الجوال")
    customer_name = models.CharField(max_length=200, blank=True, verbose_name="الاسم")
    payment_method = models.CharField(max_length=20, choices=PAYMENT_METHODS, verbose_name="وسيلة الدفع")
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    firm = models.ForeignKey(
        Firm, on_delete=models.SET_NULL, null=True, blank=True,
        related_name='payment_codes', verbose_name="المكتب المرتبط"
    )
    max_users = models.IntegerField(default=5, verbose_name="عدد المستخدمين المسموح")
    created_at = models.DateTimeField(auto_now_add=True)
    paid_at = models.DateTimeField(null=True, blank=True)
    expires_at = models.DateTimeField(verbose_name="صلاحية الرمز حتى")
    activated_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = "رمز دفع"
        verbose_name_plural = "رموز الدفع"

    def __str__(self):
        return f"{self.code} - {self.amount_yer} ريال ({self.get_payment_method_display()})"

    @staticmethod
    def generate_code():
        import random
        import string
        chars = string.digits
        while True:
            code = ''.join(random.choices(chars, k=8))
            if not PaymentCode.objects.filter(code=code).exists():
                return code

    @property
    def is_expired(self):
        return timezone.now() > self.expires_at


class Payment(models.Model):
    METHOD_CHOICES = [
        ('paypal', 'PayPal'),
        ('bank_transfer', 'تحويل بنكي'),
        ('cash', 'نقدي'),
        ('jeel', 'جوالي'),
        ('geep', 'جيب'),
        ('karimi', 'الكريمي'),
        ('fulousk', 'فلوسك'),
    ]
    invoice = models.ForeignKey(Invoice, on_delete=models.CASCADE, related_name='billing_payments')
    firm = models.ForeignKey(Firm, on_delete=models.CASCADE, related_name='billing_payments')
    amount_yer = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="المبلغ بالريال")
    method = models.CharField(max_length=20, choices=METHOD_CHOICES)
    transaction_id = models.CharField(max_length=200, blank=True)
    is_confirmed = models.BooleanField(default=False)
    confirmed_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True)
    notes = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"دفعة {self.firm.name} - {self.amount_yer} ريال ({self.get_method_display()})"
