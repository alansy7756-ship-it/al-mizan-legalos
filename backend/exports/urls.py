from django.urls import path
from . import views

urlpatterns = [
    path('invoices/', views.export_invoices, name='export-invoices'),
    path('cases/', views.export_cases, name='export-cases'),
    path('clients/', views.export_clients, name='export-clients'),
]
