from django.contrib import admin
from .models import Invoice, InvoiceItem

class InvoiceItemInline(admin.TabularInline):
    model = InvoiceItem
    extra = 1

@admin.register(Invoice)
class InvoiceAdmin(admin.ModelAdmin):
    list_display = ['number', 'amount', 'status', 'client', 'firm', 'due_date', 'payment_method', 'created_at']
    list_filter = ['status', 'firm', 'payment_method']
    search_fields = ['number', 'description']
    inlines = [InvoiceItemInline]
    readonly_fields = ['created_by', 'created_at', 'updated_at']

@admin.register(InvoiceItem)
class InvoiceItemAdmin(admin.ModelAdmin):
    list_display = ['description', 'invoice', 'quantity', 'unit_price', 'total']
