from rest_framework import permissions
from rest_framework.exceptions import PermissionDenied
from core.base_views import FirmScopedViewSet
from .models import Event
from .serializers import EventSerializer

class EventViewSet(FirmScopedViewSet):
    model = Event
    serializer_class = EventSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _optimize_queryset(self, qs):
        return qs.select_related('case', 'created_by')

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(firm=user.firm)
        date_from = self.request.query_params.get('date_from')
        date_to = self.request.query_params.get('date_to')
        event_type = self.request.query_params.get('event_type')
        case = self.request.query_params.get('case')
        if date_from:
            qs = qs.filter(start_time__gte=date_from)
        if date_to:
            qs = qs.filter(end_time__lte=date_to)
        if event_type:
            qs = qs.filter(event_type=event_type)
        if case:
            qs = qs.filter(case_id=case)
        return qs

    def perform_create(self, serializer):
        user = self.request.user
        if not user.firm:
            raise PermissionDenied('لا يمكن إنشاء حدث بدون ربط مكتب')
        serializer.save(firm=user.firm, created_by=user)
