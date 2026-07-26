from rest_framework import viewsets, permissions, generics, status
from rest_framework.response import Response
from rest_framework.decorators import action
from django.contrib.auth import get_user_model, authenticate
from rest_framework_simplejwt.tokens import RefreshToken
from .serializers import UserSerializer, RegisterSerializer, LoginSerializer, FirmSerializer
from core.base_views import FirmScopedViewSet

User = get_user_model()

class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    permission_classes = [permissions.AllowAny]
    serializer_class = RegisterSerializer

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        refresh = RefreshToken.for_user(user)
        return Response({
            'user': UserSerializer(user).data,
            'refresh': str(refresh),
            'access': str(refresh.access_token),
        }, status=status.HTTP_201_CREATED)

class LoginView(generics.GenericAPIView):
    serializer_class = LoginSerializer
    permission_classes = [permissions.AllowAny]

    def post(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = authenticate(
            email=serializer.validated_data['email'],
            password=serializer.validated_data['password']
        )
        if not user:
            return Response({'error': 'البريد الإلكتروني أو كلمة المرور غير صحيحة'}, status=status.HTTP_401_UNAUTHORIZED)

        # Check if user has 2FA enabled
        from django_otp.plugins.otp_totp.models import TOTPDevice
        totp_device = TOTPDevice.objects.filter(user=user, confirmed=True).first()
        if totp_device:
            return Response({
                'requires_2fa': True,
                'user_id': user.id,
                'message': 'يرجى إدخال رمز التحقق الثنائي',
            })

        refresh = RefreshToken.for_user(user)
        firms = []
        if user.firm:
            firms = [FirmSerializer(user.firm).data]
        else:
            from firms.models import Firm
            active_firms = Firm.objects.filter(is_active=True)
            if active_firms.exists():
                firms = FirmSerializer(active_firms, many=True).data

        return Response({
            'user': UserSerializer(user).data,
            'refresh': str(refresh),
            'access': str(refresh.access_token),
            'firms': firms,
        })

class LogoutView(generics.GenericAPIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        refresh_token = request.data.get('refresh')
        if refresh_token:
            from .blacklist import blacklist_token
            blacklist_token(refresh_token)
        return Response({'message': 'تم تسجيل الخروج بنجاح'})

class UserViewSet(FirmScopedViewSet):
    model = User
    serializer_class = UserSerializer

    def _filter_by_firm(self, user):
        qs = self.model_class.objects.all() if user.is_staff else self.model_class.objects.filter(firm=user.firm)
        firm_id = self.request.query_params.get('firm')
        if firm_id:
            qs = qs.filter(firm_id=firm_id)
        elif not user.is_staff:
            qs = qs.filter(firm=user.firm)
        return qs

    def _optimize_queryset(self, qs):
        return qs.select_related('firm')

    @action(detail=False, methods=['get'])
    def me(self, request):
        return Response(UserSerializer(request.user).data)
