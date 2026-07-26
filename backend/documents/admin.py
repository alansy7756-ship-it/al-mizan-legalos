from django.contrib import admin
from .models import Document

@admin.register(Document)
class DocumentAdmin(admin.ModelAdmin):
    list_display = ['title', 'file_type', 'case', 'client', 'firm', 'uploaded_by', 'created_at']
    list_filter = ['file_type', 'firm']
    search_fields = ['title', 'notes']
