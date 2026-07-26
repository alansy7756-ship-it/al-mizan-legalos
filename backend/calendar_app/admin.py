from django.contrib import admin
from .models import Event

@admin.register(Event)
class EventAdmin(admin.ModelAdmin):
    list_display = ['title', 'event_type', 'start_time', 'case', 'firm']
    list_filter = ['event_type', 'firm']
    search_fields = ['title', 'description']
