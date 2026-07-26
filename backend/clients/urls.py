from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'portal', views.ClientPortalViewSet, basename='client-portal')
router.register(r'', views.ClientViewSet, basename='client')

urlpatterns = [
    path('login/', views.client_login, name='client-login'),
    path('register/', views.client_register, name='client-register'),
    path('visitor/lookup/', views.visitor_lookup, name='visitor-lookup'),
    path('public/laws/', views.public_laws, name='public-laws'),
    path('public/firms/', views.public_firms, name='public-firms'),
    path('', include(router.urls)),
]
