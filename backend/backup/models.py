from django.db import models
from django.conf import settings

class BackupLog(models.Model):
    STATUS_CHOICES = [
        ('pending', 'قيد الانتظار'),
        ('running', 'جاري التنفيذ'),
        ('success', 'نجح'),
        ('failed', 'فشل'),
    ]
    
    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, null=True, blank=True)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    file_path = models.CharField(max_length=500, blank=True)
    file_size = models.BigIntegerField(default=0)
    notes = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'نسخة احتياطية'
        verbose_name_plural = 'النسخ الاحتياطية'

    def __str__(self):
        return f'Backup #{self.id} - {self.created_at.strftime("%Y-%m-%d %H:%M")}'
