from django.db import models
from django.conf import settings

class Event(models.Model):
    EVENT_TYPES = [
        ('hearing', 'جلسة محكمة'),
        ('meeting', 'اجتماع'),
        ('deadline', 'موعد نهائي'),
        ('reminder', 'تذكير'),
    ]

    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, related_name='events')
    case = models.ForeignKey('cases.Case', on_delete=models.SET_NULL, null=True, blank=True)
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True)
    event_type = models.CharField(max_length=20, choices=EVENT_TYPES)
    start_time = models.DateTimeField()
    end_time = models.DateTimeField()
    location = models.CharField(max_length=255, blank=True)
    is_all_day = models.BooleanField(default=False)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-start_time']
        indexes = [
            models.Index(fields=['firm', 'start_time']),
        ]

    def __str__(self):
        return f'{self.title} - {self.start_time.strftime("%Y-%m-%d %H:%M")}'
