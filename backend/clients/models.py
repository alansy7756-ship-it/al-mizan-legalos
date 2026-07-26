from django.db import models
from django.contrib.auth import get_user_model

User = get_user_model()

class Client(models.Model):
    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, related_name='clients')
    name = models.CharField(max_length=200)
    phone = models.CharField(max_length=20, blank=True)
    email = models.EmailField(blank=True)
    address = models.TextField(blank=True)
    id_number = models.CharField(max_length=50, blank=True, help_text="رقم الهوية")
    notes = models.TextField(blank=True)
    is_active = models.BooleanField(default=True)
    user = models.OneToOneField(User, on_delete=models.SET_NULL, null=True, blank=True, related_name='client_profile')
    created_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, related_name='created_clients')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'عميل'
        verbose_name_plural = 'العملاء'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['firm', 'is_active']),
            models.Index(fields=['firm', 'email']),
        ]

    def __str__(self):
        return self.name


class Consultation(models.Model):
    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, related_name='consultations')
    client = models.ForeignKey(Client, on_delete=models.CASCADE, related_name='consultations')
    subject = models.CharField(max_length=300)
    question = models.TextField()
    status = models.CharField(max_length=20, choices=[
        ('pending', 'قيد الدراسة'),
        ('answered', 'تم الرد'),
        ('closed', 'مغلقة'),
    ], default='pending')
    answer = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'استشارة قانونية'
        verbose_name_plural = 'الاستشارات القانونية'
        ordering = ['-created_at']

    def __str__(self):
        return f"استشارة {self.subject} - {self.client.name}"
