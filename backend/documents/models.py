from django.db import models

class Document(models.Model):
    firm = models.ForeignKey('firms.Firm', on_delete=models.CASCADE, related_name='documents')
    case = models.ForeignKey('cases.Case', on_delete=models.SET_NULL, null=True, blank=True, related_name='documents')
    client = models.ForeignKey('clients.Client', on_delete=models.SET_NULL, null=True, blank=True, related_name='documents')
    title = models.CharField(max_length=300)
    file = models.FileField(upload_to='documents/%Y/%m/', blank=True)
    file_type = models.CharField(max_length=50, blank=True)
    notes = models.TextField(blank=True)
    uploaded_by = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'مستند'
        verbose_name_plural = 'المستندات'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['firm', 'case']),
            models.Index(fields=['firm', 'client']),
            models.Index(fields=['firm', 'created_at']),
        ]

    def __str__(self):
        return self.title
