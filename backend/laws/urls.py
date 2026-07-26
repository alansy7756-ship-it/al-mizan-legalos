from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'articles', views.ArticleViewSet, basename='article')
router.register(r'', views.LawViewSet, basename='law')

urlpatterns = [
    path('', include(router.urls)),
]
