from django.db import models

class Case(models.Model):
    STAGE_CHOICES = [
        ('investigation', 'تحقيق'),
        ('trial', 'محاكمة'),
        ('appeal', 'استئناف'),
        ('execution', 'تنفيذ'),
        ('closed', 'مغلقة'),
    ]
    STATUS_CHOICES = [
        ('active', 'نشطة'),
        ('pending', 'معلقة'),
        ('closed', 'مغلقة'),
        ('archived', 'مؤرشفة'),
    ]
    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, related_name='cases')
    client = models.ForeignKey('clients.Client', on_delete=models.SET_NULL, null=True, related_name='cases')
    title = models.CharField(max_length=500)
    case_number = models.CharField(max_length=100, blank=True)
    court = models.CharField(max_length=200, blank=True)
    stage = models.CharField(max_length=20, choices=STAGE_CHOICES, default='investigation')
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='active')
    description = models.TextField(blank=True)
    assigned_to = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, related_name='assigned_cases')
    created_by = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, related_name='created_cases')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'قضية'
        verbose_name_plural = 'القضايا'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['firm', 'status']),
            models.Index(fields=['firm', 'client']),
            models.Index(fields=['firm', 'assigned_to']),
        ]

    def __str__(self):
        return f"{self.case_number or 'بدون رقم'} - {self.title}"

class Session(models.Model):
    case = models.ForeignKey(Case, on_delete=models.CASCADE, related_name='sessions')
    date = models.DateTimeField()
    location = models.CharField(max_length=200, blank=True)
    judge = models.CharField(max_length=200, blank=True)
    notes = models.TextField(blank=True)
    outcome = models.TextField(blank=True)
    trainee_notes = models.TextField(blank=True, help_text="مسودة محضر الجلسة من المتدرب")
    approved_by_lawyer = models.BooleanField(default=False, help_text="اعتماد محضر الجلسة من المحامي الرئيسي")
    created_by = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'جلسة'
        verbose_name_plural = 'الجلسات'
        ordering = ['-date']
        indexes = [
            models.Index(fields=['case', 'date']),
        ]

    def __str__(self):
        return f"جلسة {self.case.title} - {self.date}"
