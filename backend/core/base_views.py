"""
قاعدة موحدة لجميع الـ Viewsets لعزل البيانات بين المكاتب (Multi-Tenant)
يضمن:
1. تصفية تلقائية صارمة حسب firm
2. ربط تلقائي للمكتب عند الإنشاء
3. رفض الوصول لبيانات المكاتب الأخرى
4. تحسين الأداء مع select_related / prefetch_related
"""
from rest_framework import viewsets
from rest_framework.exceptions import PermissionDenied, NotAuthenticated


class FirmScopedViewSet(viewsets.ModelViewSet):
    """
    كلاس العزل الأساسي للمشروع (Multi-Tenancy).
    يضمن عزل البيانات بشكل صارم على مستوى قاعدة البيانات ومنع الثغرات الأمنية.
    """

    @property
    def model_class(self):
        return self.get_serializer_class().Meta.model

    def get_queryset(self):
        user = self.request.user

        if not user or not user.is_authenticated:
            raise NotAuthenticated("يجب تسجيل الدخول أولاً للوصول إلى هذه البيانات.")

        if getattr(user, 'firm', None):
            qs = self._filter_by_firm(user)
            return self._optimize_queryset(qs)

        return self.model_class.objects.none()

    def _filter_by_firm(self, user):
        """أعد تعريف هذه الدالة في الفئات الفرعية للتصفية حسب المكتب.
        الافتراضي: يستخدم الحقل المباشر firm إن وُجد."""
        model_class = self.model_class
        if hasattr(model_class, 'firm'):
            return model_class.objects.filter(firm=user.firm)
        return model_class.objects.none()

    def _optimize_queryset(self, queryset):
        """أعد تعريف هذه الدالة في الفئات الفرعية لإضافة select_related / prefetch_related"""
        return queryset

    def perform_create(self, serializer):
        user = self.request.user
        if not getattr(user, 'firm', None):
            raise PermissionDenied('لا يمكن إنشاء بيانات بدون ربط حسابك بمكتب محاماة معتمد.')

        # التحقق من حدود الباقة والاشتراك للمكتب
        model_name = self.model_class.__name__.lower()
        limit_map = {
            'case': 'cases',
            'client': 'clients',
            'user': 'users',
        }
        if model_name in limit_map:
            from billing.utils import check_firm_limit
            allowed, error_msg = check_firm_limit(user.firm, limit_map[model_name])
            if not allowed:
                raise PermissionDenied(error_msg)

        extra = {'firm': user.firm}
        if hasattr(self.model_class, 'created_by'):
            extra['created_by'] = user
        serializer.save(**extra)
