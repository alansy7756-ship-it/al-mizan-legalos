from django.urls import path, include
from rest_framework.routers import DefaultRouter
from rest_framework_simplejwt.views import TokenRefreshView
from . import views
from . import twofa_views

router = DefaultRouter()
router.register(r'users', views.UserViewSet, basename='user')

urlpatterns = [
    path('register/', views.RegisterView.as_view(), name='register'),
    path('login/', views.LoginView.as_view(), name='login'),
    path('logout/', views.LogoutView.as_view(), name='logout'),
    path('refresh/', TokenRefreshView.as_view(), name='token-refresh'),
    # 2FA endpoints
    path('auth/2fa/enable/', twofa_views.enable_2fa, name='2fa-enable'),
    path('auth/2fa/verify/', twofa_views.verify_2fa, name='2fa-verify'),
    path('auth/2fa/disable/', twofa_views.disable_2fa, name='2fa-disable'),
    path('auth/2fa/status/', twofa_views.check_2fa_status, name='2fa-status'),
    path('auth/2fa/login/', twofa_views.login_2fa, name='2fa-login'),
    path('login/2fa/', twofa_views.login_2fa, name='login-2fa'),
    path('', include(router.urls)),
]
