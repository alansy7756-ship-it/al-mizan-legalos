from rest_framework import permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from core.base_views import FirmScopedViewSet
from .models import Task
from .serializers import TaskSerializer
from cases.models import Session
from cases.serializers import SessionSerializer

class TaskViewSet(FirmScopedViewSet):
    model = Task
    serializer_class = TaskSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _optimize_queryset(self, qs):
        return qs.select_related('assigned_to', 'case', 'created_by')

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(firm=user.firm)
        if getattr(user, 'role', '').lower() == 'trainee':
            qs = qs.filter(assigned_to=user)
        case = self.request.query_params.get('case')
        assigned = self.request.query_params.get('assigned_to')
        status = self.request.query_params.get('status')
        if case:
            qs = qs.filter(case_id=case)
        if assigned:
            qs = qs.filter(assigned_to_id=assigned)
        if status:
            qs = qs.filter(status=status)
        return qs


class TraineePortalViewSet(viewsets.ViewSet):
    permission_classes = [permissions.IsAuthenticated]

    @action(detail=True, methods=['patch', 'get'])
    def task_update(self, request, pk=None):
        user = request.user
        try:
            task = Task.objects.get(pk=pk, firm=user.firm)
        except Task.DoesNotExist:
            return Response({'error': 'المهمة غير موجودة'}, status=404)
        
        if user.role.lower() == 'trainee' and task.assigned_to != user:
            return Response({'error': 'ليس لديك صلاحية لتعديل هذه المهمة'}, status=403)

        if request.method == 'GET':
            return Response(TaskSerializer(task).data)

        status_val = request.data.get('status')
        description = request.data.get('description')
        if status_val:
            task.status = status_val
        if description:
            task.description = f"{task.description}\n\n[تعليق المتدرب]: {description}"
        task.save()
        return Response({
            'message': 'تم تحديث المهمة بنجاح',
            'task': TaskSerializer(task).data
        })

    @action(detail=True, methods=['post'])
    def hearing_notes(self, request, pk=None):
        user = request.user
        try:
            session = Session.objects.get(pk=pk, case__firm=user.firm)
        except Session.DoesNotExist:
            return Response({'error': 'الجلسة غير موجودة'}, status=404)

        notes = request.data.get('notes', '')
        if not notes:
            return Response({'error': 'محتوى محضر الجلسة مطلوب'}, status=400)

        session.trainee_notes = notes
        session.approved_by_lawyer = False
        session.save()

        return Response({
            'message': 'تم رفع مسودة محضر الجلسة بنجاح في انتظار اعتماد المحامي الرئيسي',
            'session_id': session.id,
            'trainee_notes': session.trainee_notes
        })
