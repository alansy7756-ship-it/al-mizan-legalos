from django.db import models

class Law(models.Model):
    title = models.CharField(max_length=500)
    law_number = models.CharField(max_length=50, blank=True)
    year = models.IntegerField(null=True, blank=True)
    category = models.CharField(max_length=100, blank=True)
    description = models.TextField(blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'قانون'
        verbose_name_plural = 'القوانين'
        ordering = ['-year', 'title']

    def __str__(self):
        return f"{self.title} ({self.year})"

class Article(models.Model):
    law = models.ForeignKey(Law, on_delete=models.CASCADE, related_name='articles')
    number = models.CharField(max_length=20)
    title = models.CharField(max_length=500, blank=True)
    content = models.TextField()
    chapter = models.CharField(max_length=200, blank=True)
    is_active = models.BooleanField(default=True)

    class Meta:
        verbose_name = 'مادة'
        verbose_name_plural = 'المواد'
        ordering = ['law', 'number']

    def __str__(self):
        return f"المادة {self.number} - {self.law.title}"
