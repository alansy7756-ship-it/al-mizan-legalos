from django.db import models
from django.conf import settings
from firms.models import Firm


class Notification(models.Model):
    TYPE_CHOICES = [
        ('case_created', 'قضية جديدة'),
        ('hearing_reminder', 'تذكير جلسة'),
        ('task_due', 'مهمة مستحقة'),
        ('invoice_overdue', 'فاتورة متأخرة'),
        ('subscription_expiring', 'اشتراك وشيك الانتهاء'),
        ('document_shared', 'مستند مشترك'),
    ]
    firm = models.ForeignKey(Firm, on_delete=models.CASCADE, related_name='notifications')
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='notifications')
    type = models.CharField(max_length=30, choices=TYPE_CHOICES)
    title = models.CharField(max_length=255)
    message = models.TextField()
    is_read = models.BooleanField(default=False)
    link = models.CharField(max_length=500, blank=True)
    related_id = models.CharField(max_length=50, blank=True, help_text='ID of related object (case, task, etc.)')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'إشعار'
        verbose_name_plural = 'الإشعارات'
        indexes = [
            models.Index(fields=['user', 'is_read']),
            models.Index(fields=['firm', 'created_at']),
        ]

    def __str__(self):
        return f"[{self.get_type_display()}] {self.title}"


class DeviceToken(models.Model):
    PLATFORM_CHOICES = [
        ('android', 'Android'),
        ('ios', 'iOS'),
        ('web', 'Web'),
    ]
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='device_tokens',
    )
    token = models.CharField(max_length=500, unique=True)
    platform = models.CharField(max_length=20, choices=PLATFORM_CHOICES)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'جهاز'
        verbose_name_plural = 'الأجهزة'
        indexes = [
            models.Index(fields=['user', 'is_active']),
        ]

    def __str__(self):
        return f'{self.user.email} - {self.platform}'
