from rest_framework import viewsets, permissions
from rest_framework.exceptions import PermissionDenied
from .models import Law, Article
from .serializers import LawSerializer, ArticleSerializer

class LawViewSet(viewsets.ReadOnlyModelViewSet):
    """القوانين مرجعية عامة - قراءة فقط لجميع المستخدمين"""
    queryset = Law.objects.all()
    serializer_class = LawSerializer
    permission_classes = [permissions.IsAuthenticated]
    search_fields = ['title', 'law_number', 'category']
    filterset_fields = ['category', 'year', 'is_active']

    def perform_create(self, serializer):
        if not self.request.user.is_staff:
            raise PermissionDenied('فريق الدعم الفني فقط يمكنه إضافة القوانين')
        serializer.save()

    def perform_update(self, serializer):
        if not self.request.user.is_staff:
            raise PermissionDenied('فريق الدعم الفني فقط يمكنه تعديل القوانين')
        serializer.save()

    def perform_destroy(self, instance):
        if not self.request.user.is_staff:
            raise PermissionDenied('فريق الدعم الفني فقط يمكنه حذف القوانين')
        instance.delete()

class ArticleViewSet(viewsets.ReadOnlyModelViewSet):
    """المواد القانونية مرجعية عامة - قراءة فقط"""
    queryset = Article.objects.all()
    serializer_class = ArticleSerializer
    permission_classes = [permissions.IsAuthenticated]
    search_fields = ['number', 'title', 'content']
    filterset_fields = ['law', 'chapter', 'is_active']

    def perform_create(self, serializer):
        if not self.request.user.is_staff:
            raise PermissionDenied('فريق الدعم الفني فقط يمكنه إضافة المواد')
        serializer.save()

    def perform_update(self, serializer):
        if not self.request.user.is_staff:
            raise PermissionDenied('فريق الدعم الفني فقط يمكنه تعديل المواد')
        serializer.save()

    def perform_destroy(self, instance):
        if not self.request.user.is_staff:
            raise PermissionDenied('فريق الدعم الفني فقط يمكنه حذف المواد')
        instance.delete()
