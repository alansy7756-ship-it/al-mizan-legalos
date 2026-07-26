from rest_framework import serializers
from .models import Plan, Subscription, Invoice, Payment
from firms.models import Firm

class PlanSerializer(serializers.ModelSerializer):
    duration_display = serializers.CharField(source='get_duration_display', read_only=True)

    class Meta:
        model = Plan
        fields = '__all__'

class SubscriptionSerializer(serializers.ModelSerializer):
    plan_name = serializers.CharField(source='plan.name', read_only=True)
    firm_name = serializers.CharField(source='firm.name', read_only=True)

    class Meta:
        model = Subscription
        fields = '__all__'
        read_only_fields = ['id', 'firm', 'created_at', 'updated_at', 'start_date']

class BillingInvoiceSerializer(serializers.ModelSerializer):
    plan_name = serializers.CharField(source='plan.name', read_only=True)
    firm_name = serializers.CharField(source='firm.name', read_only=True)

    class Meta:
        model = Invoice
        fields = '__all__'
        read_only_fields = ['id', 'firm', 'created_at', 'updated_at']

class PaymentSerializer(serializers.ModelSerializer):
    firm_name = serializers.CharField(source='firm.name', read_only=True)

    class Meta:
        model = Payment
        fields = '__all__'
        read_only_fields = ['id', 'firm', 'created_at', 'is_confirmed', 'confirmed_by']

class CreateSubscriptionSerializer(serializers.Serializer):
    plan_id = serializers.IntegerField()

    def validate_plan_id(self, value):
        try:
            plan = Plan.objects.get(id=value, is_active=True)
        except Plan.DoesNotExist:
            raise serializers.ValidationError("الخطة غير موجودة")
        return value
