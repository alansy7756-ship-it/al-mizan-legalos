from django.contrib import admin
from .models import Case, Session

@admin.register(Case)
class CaseAdmin(admin.ModelAdmin):
    list_display = ['title', 'case_number', 'court', 'stage', 'status', 'firm', 'client']
    list_filter = ['stage', 'status', 'firm']
    search_fields = ['title', 'case_number', 'court']

@admin.register(Session)
class SessionAdmin(admin.ModelAdmin):
    list_display = ['case', 'date', 'location', 'judge']
    list_filter = ['date', 'location']
    search_fields = ['case__title', 'judge', 'notes']
