from rest_framework import permissions
from core.base_views import FirmScopedViewSet
from .models import AuditLog
from .serializers import AuditLogSerializer

class AuditLogViewSet(FirmScopedViewSet):
    serializer_class = AuditLogSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(firm=user.firm)
        model = self.request.query_params.get('model')
        action = self.request.query_params.get('action')
        if model:
            qs = qs.filter(model_name__iexact=model)
        if action:
            qs = qs.filter(action=action)
        return qs

    def _optimize_queryset(self, qs):
        return qs.select_related('user')[:200]
