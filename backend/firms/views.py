from rest_framework import viewsets, permissions, status
from rest_framework.response import Response
from rest_framework.decorators import action
from django.utils import timezone
from datetime import timedelta
from .models import Firm, ActivationCode
from .serializers import FirmSerializer, ActivateFirmSerializer

class FirmViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Firm.objects.all()
    serializer_class = FirmSerializer
    permission_classes = [permissions.IsAuthenticated]

    @action(detail=False, methods=['get'])
    def my(self, request):
        if request.user.firm:
            return Response(FirmSerializer(request.user.firm).data)
        return Response({'detail': 'لا يوجد مكتب قانوني مرتبط'}, status=status.HTTP_404_NOT_FOUND)

    @action(detail=False, methods=['post'], url_path='activate')
    def activate(self, request):
        if not request.user.firm:
            return Response({'detail': 'يجب أن تكون مرتبطاً بمكتب قانوني لتفعيله.'}, status=status.HTTP_400_BAD_REQUEST)
        
        # Check permissions: only lead_lawyer can activate the firm
        if request.user.role != 'lead_lawyer' and request.user.role != 'engineer':
            return Response({'detail': 'فقط المحامي الرئيسي أو مسؤول النظام لديه صلاحية التفعيل.'}, status=status.HTTP_430_FORBIDDEN if hasattr(status, 'HTTP_430_FORBIDDEN') else status.HTTP_403_FORBIDDEN)

        serializer = ActivateFirmSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        code_str = serializer.validated_data['code'].strip()

        try:
            act_code = ActivationCode.objects.get(code=code_str)
        except ActivationCode.DoesNotExist:
            return Response({'detail': 'كود التفعيل غير صحيح أو غير موجود.'}, status=status.HTTP_400_BAD_REQUEST)

        if act_code.is_used:
            return Response({'detail': 'كود التفعيل هذا مستخدم مسبقاً.'}, status=status.HTTP_400_BAD_REQUEST)

        firm = request.user.firm
        now = timezone.now()

        # Update Firm activation status
        firm.is_activated = True
        
        # Calculate new end date (if already activated and has time, add to it; otherwise start from now)
        start_date = firm.subscription_end_date if (firm.subscription_end_date and firm.subscription_end_date > now) else now
        firm.subscription_end_date = start_date + timedelta(days=act_code.duration_months * 30)
        firm.save()

        # Mark activation code as used
        act_code.is_used = True
        act_code.used_by = firm
        act_code.used_at = now
        act_code.save()

        return Response({
            'message': f'تم تفعيل المكتب بنجاح لمدة {act_code.duration_months} أشهر!',
            'firm': FirmSerializer(firm).data
        }, status=status.HTTP_200_OK)
