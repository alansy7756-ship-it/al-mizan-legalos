from rest_framework import serializers
from .models import Firm, ActivationCode

class FirmSerializer(serializers.ModelSerializer):
    slug = serializers.SerializerMethodField()
    plan = serializers.CharField(source='subscription', read_only=True)

    class Meta:
        model = Firm
        fields = ['id', 'name', 'slug', 'plan', 'license_number', 'address', 'phone', 'email', 'subscription', 'is_active', 'is_activated', 'subscription_end_date', 'max_users', 'created_at', 'updated_at']
        read_only_fields = ['id', 'slug', 'plan', 'is_activated', 'subscription_end_date', 'created_at', 'updated_at']

    def get_slug(self, obj):
        import re
        return re.sub(r'[^a-z0-9]+', '-', obj.name.lower()).strip('-')


class ActivationCodeSerializer(serializers.ModelSerializer):
    class Meta:
        model = ActivationCode
        fields = '__all__'
        read_only_fields = ['id', 'is_used', 'used_by', 'used_at', 'created_at']


class ActivateFirmSerializer(serializers.Serializer):
    code = serializers.CharField(required=True, help_text="كود التفعيل")
