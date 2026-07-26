from rest_framework import permissions
from rest_framework.exceptions import PermissionDenied
from core.base_views import FirmScopedViewSet
from .models import Case, Session
from .serializers import CaseSerializer, SessionSerializer

class CaseViewSet(FirmScopedViewSet):
    model = Case
    serializer_class = CaseSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _optimize_queryset(self, qs):
        return qs.select_related('client', 'assigned_to')

class SessionViewSet(FirmScopedViewSet):
    model = Session
    serializer_class = SessionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _optimize_queryset(self, qs):
        return qs.select_related('case', 'created_by')

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(case__firm=user.firm)
        case = self.request.query_params.get('case')
        if case:
            qs = qs.filter(case_id=case)
        return qs

    def perform_create(self, serializer):
        user = self.request.user
        case_id = self.request.data.get('case')
        if case_id:
            if not Case.objects.filter(id=case_id, firm=user.firm).exists():
                raise PermissionDenied('القضية غير موجودة في مكتبك')
        serializer.save(created_by=user)
