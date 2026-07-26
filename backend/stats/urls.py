from django.urls import path
from . import views

urlpatterns = [
    path('firm/', views.firm_statistics, name='firm-statistics'),
    path('system/', views.system_statistics, name='system-statistics'),
]
