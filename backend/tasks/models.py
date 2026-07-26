from django.db import models

class Task(models.Model):
    PRIORITY_CHOICES = [
        ('low', 'منخفضة'),
        ('medium', 'متوسطة'),
        ('high', 'عالية'),
        ('urgent', 'عاجلة'),
    ]
    STATUS_CHOICES = [
        ('todo', 'للتنفيذ'),
        ('in_progress', 'قيد التنفيذ'),
        ('review', 'مراجعة'),
        ('done', 'منجزة'),
    ]
    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, related_name='tasks')
    title = models.CharField(max_length=300)
    description = models.TextField(blank=True)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='todo')
    priority = models.CharField(max_length=20, choices=PRIORITY_CHOICES, default='medium')
    assigned_to = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, related_name='tasks')
    case = models.ForeignKey('cases.Case', on_delete=models.SET_NULL, null=True, blank=True, related_name='tasks')
    due_date = models.DateField(null=True, blank=True)
    created_by = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, related_name='created_tasks')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'مهمة'
        verbose_name_plural = 'المهام'
        ordering = ['-priority', 'due_date']
        indexes = [
            models.Index(fields=['firm', 'status']),
            models.Index(fields=['firm', 'assigned_to']),
            models.Index(fields=['firm', 'case']),
            models.Index(fields=['firm', 'priority', 'due_date']),
        ]

    def __str__(self):
        return self.title
