from django.db import models

class Firm(models.Model):
    SUBSCRIPTION_CHOICES = [
        ('free', 'مجاني'),
        ('basic', 'أساسي'),
        ('premium', 'مميز'),
        ('enterprise', 'مؤسسي'),
    ]
    name = models.CharField(max_length=200)
    license_number = models.CharField(max_length=100, blank=True)
    address = models.TextField(blank=True)
    phone = models.CharField(max_length=20, blank=True)
    email = models.EmailField(blank=True)
    subscription = models.CharField(max_length=20, choices=SUBSCRIPTION_CHOICES, default='free')
    is_active = models.BooleanField(default=True)
    is_activated = models.BooleanField(default=False, verbose_name="مفعّل بكود نشاط")
    subscription_end_date = models.DateTimeField(null=True, blank=True, verbose_name="تاريخ انتهاء التفعيل")
    max_users = models.IntegerField(default=5)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'مكتب'
        verbose_name_plural = 'المكاتب'
        ordering = ['name']

    def __str__(self):
        return self.name


class ActivationCode(models.Model):
    code = models.CharField(max_length=50, unique=True, verbose_name="كود التفعيل")
    duration_months = models.IntegerField(default=1, verbose_name="المدة بالأشهر")
    is_used = models.BooleanField(default=False, verbose_name="مستخدم")
    used_by = models.ForeignKey(Firm, on_delete=models.SET_NULL, null=True, blank=True, related_name='used_activation_codes', verbose_name="المكتب المستخدم")
    used_at = models.DateTimeField(null=True, blank=True, verbose_name="تاريخ الاستخدام")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'كود تفعيل'
        verbose_name_plural = 'أكواد التفعيل'
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.code} ({self.duration_months} أشهر)"
