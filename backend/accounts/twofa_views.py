from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import get_user_model
from rest_framework_simplejwt.tokens import RefreshToken
import qrcode
import qrcode.image.svg
import io
import base64

User = get_user_model()


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def enable_2fa(request):
    from django_otp.plugins.otp_totp.models import TOTPDevice
    device, created = TOTPDevice.objects.get_or_create(
        user=request.user,
        defaults={'name': f"{request.user.email} - TOTP", 'confirmed': False}
    )
    if not created and device.confirmed:
        return Response({'message': '2FA already enabled', 'enabled': True})

    factory = qrcode.image.svg.SvgImage
    img = qrcode.make(device.config_url, image_factory=factory)
    buffer = io.BytesIO()
    img.save(buffer)
    qr_svg = base64.b64encode(buffer.getvalue()).decode()

    return Response({
        'qr_code': f'data:image/svg+xml;base64,{qr_svg}',
        'secret': device.key,
        'device_id': device.id,
    })


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def verify_2fa(request):
    from django_otp.plugins.otp_totp.models import TOTPDevice
    token = request.data.get('token')
    device_id = request.data.get('device_id')

    try:
        device = TOTPDevice.objects.get(id=device_id, user=request.user)
    except TOTPDevice.DoesNotExist:
        return Response({'error': 'Device not found'}, status=404)

    if device.verify_token(token):
        device.confirmed = True
        device.save()
        return Response({'message': '2FA enabled successfully', 'enabled': True})
    return Response({'error': 'Invalid token'}, status=400)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def disable_2fa(request):
    from django_otp.plugins.otp_totp.models import TOTPDevice
    TOTPDevice.objects.filter(user=request.user).delete()
    return Response({'message': '2FA disabled', 'enabled': False})


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def check_2fa_status(request):
    from django_otp.plugins.otp_totp.models import TOTPDevice
    device = TOTPDevice.objects.filter(user=request.user, confirmed=True).first()
    return Response({'enabled': device is not None})


@api_view(['POST'])
@permission_classes([AllowAny])
def login_2fa(request):
    from django_otp.plugins.otp_totp.models import TOTPDevice
    from accounts.serializers import UserSerializer, FirmSerializer

    user_id = request.data.get('user_id')
    token = request.data.get('token')

    if not user_id or not token:
        return Response({'error': 'user_id and token are required'}, status=400)

    try:
        user = User.objects.get(id=user_id)
    except User.DoesNotExist:
        return Response({'error': 'User not found'}, status=404)

    device = TOTPDevice.objects.filter(user=user, confirmed=True).first()
    if not device:
        return Response({'error': '2FA not enabled for this user'}, status=400)

    if device.verify_token(token):
        refresh = RefreshToken.for_user(user)
        firms = []
        if user.firm:
            firms = [FirmSerializer(user.firm).data]
        return Response({
            'user': UserSerializer(user).data,
            'refresh': str(refresh),
            'access': str(refresh.access_token),
            'firms': firms,
        })
    return Response({'error': 'Invalid 2FA token'}, status=401)
