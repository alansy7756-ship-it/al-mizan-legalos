from django.contrib import admin
from .models import Firm, ActivationCode

@admin.register(Firm)
class FirmAdmin(admin.ModelAdmin):
    list_display = ['name', 'subscription', 'is_activated', 'subscription_end_date', 'is_active', 'created_at']
    list_filter = ['subscription', 'is_activated', 'is_active']
    search_fields = ['name']


@admin.register(ActivationCode)
class ActivationCodeAdmin(admin.ModelAdmin):
    list_display = ['code', 'duration_months', 'is_used', 'used_by', 'used_at', 'created_at']
    list_filter = ['is_used', 'duration_months']
    search_fields = ['code']
