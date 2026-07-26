from rest_framework import serializers
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from firms.models import Firm

User = get_user_model()

class UserSerializer(serializers.ModelSerializer):
    firm_id = serializers.IntegerField(source='firm.id', read_only=True, allow_null=True)
    firm_name = serializers.CharField(source='firm.name', read_only=True, allow_null=True)

    class Meta:
        model = User
        fields = ['id', 'username', 'email', 'first_name', 'last_name', 'role', 'phone', 'firm', 'firm_id', 'firm_name', 'is_active', 'created_at', 'updated_at']
        read_only_fields = ['id', 'firm_id', 'firm_name', 'created_at', 'updated_at']

class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, validators=[validate_password])
    password2 = serializers.CharField(write_only=True, required=False, allow_blank=True)
    name = serializers.CharField(write_only=True, required=False, allow_blank=True)
    first_name = serializers.CharField(required=False, allow_blank=True)
    last_name = serializers.CharField(required=False, allow_blank=True)
    username = serializers.CharField(required=False, allow_blank=True)
    firm_id = serializers.IntegerField(write_only=True, required=False, allow_null=True)

    class Meta:
        model = User
        fields = ['username', 'email', 'password', 'password2', 'name', 'first_name', 'last_name', 'role', 'phone', 'firm_id']

    def validate(self, attrs):
        p2 = attrs.pop('password2', None)
        if p2 and attrs.get('password') != p2:
            raise serializers.ValidationError({"password": "كلمة المرور غير متطابقة"})
        name = attrs.pop('name', '').strip()
        if name:
            if not attrs.get('first_name'):
                parts = name.split(' ', 1)
                attrs['first_name'] = parts[0]
                if len(parts) > 1:
                    attrs['last_name'] = parts[1]
        if not attrs.get('first_name'):
            attrs['first_name'] = attrs.get('email', '').split('@')[0]
        if not attrs.get('username'):
            attrs['username'] = attrs.get('email', '').split('@')[0]
        return attrs

    def create(self, validated_data):
        firm_id = validated_data.pop('firm_id', None)
        password = validated_data.pop('password')
        user = User(**validated_data)
        if firm_id:
            from firms.models import Firm
            try:
                user.firm = Firm.objects.get(id=firm_id)
            except Firm.DoesNotExist:
                pass
        user.set_password(password)
        user.save()
        return user

class LoginSerializer(serializers.Serializer):
    email = serializers.EmailField()
    password = serializers.CharField()

class FirmSerializer(serializers.ModelSerializer):
    slug = serializers.SerializerMethodField()
    plan = serializers.CharField(source='subscription', read_only=True)

    class Meta:
        model = Firm
        fields = ['id', 'name', 'slug', 'plan', 'is_active', 'is_activated', 'subscription_end_date']

    def get_slug(self, obj):
        import re
        return re.sub(r'[^a-z0-9]+', '-', obj.name.lower()).strip('-')
