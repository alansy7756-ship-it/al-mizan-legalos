from django.contrib import admin
from .models import Client

@admin.register(Client)
class ClientAdmin(admin.ModelAdmin):
    list_display = ['name', 'phone', 'email', 'firm', 'is_active']
    list_filter = ['firm', 'is_active']
    search_fields = ['name', 'phone', 'email', 'id_number']
