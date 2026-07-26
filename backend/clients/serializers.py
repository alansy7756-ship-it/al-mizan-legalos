from rest_framework import serializers
from django.db.models import Count, Sum
from django.contrib.auth import authenticate
from .models import Client
from accounts.models import User


class ClientSerializer(serializers.ModelSerializer):
    cases_count = serializers.SerializerMethodField()
    total_paid = serializers.SerializerMethodField()
    total_due = serializers.SerializerMethodField()

    class Meta:
        model = Client
        fields = '__all__'
        read_only_fields = ['id', 'firm', 'created_by', 'created_at', 'updated_at']

    def get_cases_count(self, obj):
        try:
            return obj.cases.count()
        except Exception:
            return 0

    def get_total_paid(self, obj):
        try:
            return float(obj.invoices.filter(status='paid').aggregate(Sum('amount'))['amount__sum'] or 0)
        except Exception:
            return 0

    def get_total_due(self, obj):
        try:
            return float(obj.invoices.filter(status__in=['sent', 'overdue']).aggregate(Sum('amount'))['amount__sum'] or 0)
        except Exception:
            return 0


class ClientLoginSerializer(serializers.Serializer):
    phone = serializers.CharField()
    password = serializers.CharField(write_only=True)

    def validate(self, data):
        phone = data.get('phone')
        password = data.get('password')
        try:
            user = User.objects.get(phone=phone)
        except User.DoesNotExist:
            raise serializers.ValidationError('رقم الجوال غير مسجل')
        if not user.check_password(password):
            raise serializers.ValidationError('كلمة المرور غير صحيحة')
        if not user.is_active:
            raise serializers.ValidationError('الحساب غير نشط')
        if user.role != 'client':
            raise serializers.ValidationError('هذا الحساب ليس حساب عميل')
        try:
            client = user.client_profile
        except Client.DoesNotExist:
            raise serializers.ValidationError('لا يوجد ملف عميل مرتبط بهذا الحساب')
        if not client.is_active:
            raise serializers.ValidationError('ملف العميل غير نشط')
        data['user'] = user
        data['client'] = client
        return data


class ClientRegisterSerializer(serializers.Serializer):
    phone = serializers.CharField()
    name = serializers.CharField(max_length=200)
    password = serializers.CharField(write_only=True, min_length=6)

    def validate_phone(self, value):
        if User.objects.filter(phone=value).exists():
            raise serializers.ValidationError('رقم الجوال مسجل مسبقاً')
        return value

    def create(self, validated_data):
        user = User.objects.create_user(
            username=validated_data['phone'],
            phone=validated_data['phone'],
            password=validated_data['password'],
            role='client',
            is_active=False,
        )
        return user
