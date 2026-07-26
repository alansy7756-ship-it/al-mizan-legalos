from rest_framework import permissions, status
from rest_framework.response import Response
from rest_framework.decorators import action
from core.base_views import FirmScopedViewSet
from .models import Conversation, Message
from .serializers import ConversationSerializer, MessageSerializer

class ConversationViewSet(FirmScopedViewSet):
    model = Conversation
    serializer_class = ConversationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _filter_by_firm(self, user):
        return self.model_class.objects.filter(participants=user)

    def perform_create(self, serializer):
        serializer.save(firm=self.request.user.firm)

    @action(detail=False, methods=['get'])
    def unread_count(self, request):
        user = request.user
        count = Message.objects.filter(
            conversation__participants=user,
            is_read=False
        ).exclude(sender=user).count()
        return Response({'unread_count': count})

class MessageViewSet(FirmScopedViewSet):
    model = Message
    serializer_class = MessageSerializer
    permission_classes = [permissions.IsAuthenticated]

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.filter(conversation__participants=user)
        conversation = self.request.query_params.get('conversation')
        if conversation:
            qs = qs.filter(conversation_id=conversation)
        return qs

    def perform_create(self, serializer):
        user = self.request.user
        conversation_id = self.request.data.get('conversation')
        if conversation_id:
            if not Conversation.objects.filter(
                id=conversation_id, participants=user
            ).exists():
                from rest_framework.exceptions import PermissionDenied
                raise PermissionDenied('المحادثة غير موجودة أو لا تملك صلاحية الوصول')
        serializer.save(sender=user)
