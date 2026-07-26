import random, string
from django.db import models
from django.conf import settings
from django.utils import timezone
from firms.models import Firm

PAYMENT_METHODS = [
    ('jeel', 'جوالي'),
    ('geep', 'جيب'),
    ('karimi', 'الكريمي'),
    ('fulousk', 'فلوسك'),
]

class PaymentCode(models.Model):
    """رمز دفع فريد لكل عملية اشتراك"""
    STATUS_CHOICES = [
        ('pending', 'بانتظار الدفع'),
        ('paid', 'تم الدفع'),
        ('expired', 'منتهي'),
        ('cancelled', 'ملغي'),
    ]
    code = models.CharField(max_length=20, unique=True)
    plan_name = models.CharField(max_length=100)
    amount_yer = models.IntegerField()
    duration_days = models.IntegerField()
    customer_phone = models.CharField(max_length=20, blank=True)
    customer_name = models.CharField(max_length=200, blank=True)
    payment_method = models.CharField(max_length=20, choices=PAYMENT_METHODS)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    firm = models.OneToOneField(Firm, on_delete=models.SET_NULL, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    paid_at = models.DateTimeField(null=True, blank=True)
    expires_at = models.DateTimeField()

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"رمز {self.code} - {self.amount_yer} ريال - {self.get_payment_method_display()}"

    @staticmethod
    def generate_code():
        """توليد رمز دفع فريد من 8 أحرف"""
        chars = string.digits
        while True:
            code = ''.join(random.choices(chars, k=8))
            if not PaymentCode.objects.filter(code=code).exists():
                return code

    @property
    def is_expired(self):
        return timezone.now() > self.expires_at
