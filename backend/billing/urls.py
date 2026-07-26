from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views
from .payment_views import PaymentIntegrationViewSet as PV
from .payment_views import YemeniPaymentViewSet, AdminPaymentControlViewSet

router = DefaultRouter()
router.register(r'plans', views.PlanViewSet)
router.register(r'subscriptions', views.SubscriptionViewSet, basename='subscription')
router.register(r'invoices', views.InvoiceViewSet, basename='invoice')
router.register(r'payments', views.PaymentViewSet, basename='payment')

urlpatterns = [
    path('', include(router.urls)),
    path('subscribe/', views.SubscriptionViewSet.as_view({'post': 'subscribe'}), name='subscribe'),
    # Yemeni payment methods (جوالي - جيب - الكريمي - فلوسك)
    path('pay/generate-code/', YemeniPaymentViewSet.as_view({'post': 'generate_code'}), name='generate_code'),
    path('pay/check-status/', YemeniPaymentViewSet.as_view({'post': 'check_status'}), name='check_status'),
    path('pay/resend-code/', YemeniPaymentViewSet.as_view({'post': 'resend_code'}), name='resend_code'),
    path('pay/methods/', YemeniPaymentViewSet.as_view({'get': 'methods'}), name='pay_methods'),
    # Admin control for payment management
    path('admin/pending/', AdminPaymentControlViewSet.as_view({'get': 'pending'}), name='admin_pending'),
    path('admin/confirm/', AdminPaymentControlViewSet.as_view({'post': 'confirm'}), name='admin_confirm'),
    path('admin/reject/', AdminPaymentControlViewSet.as_view({'post': 'reject'}), name='admin_reject'),
    # PayPal & bank (keep for international)
    path('paypal/create/', PV.as_view({'post': 'paypal_create'}), name='paypal_create'),
    path('paypal/confirm/', PV.as_view({'post': 'paypal_confirm'}), name='paypal_confirm'),
    path('bank/info/', PV.as_view({'get': 'bank_info'}), name='bank_info'),
]
