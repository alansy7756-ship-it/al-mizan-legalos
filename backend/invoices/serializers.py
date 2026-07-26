from rest_framework import serializers
from .models import Invoice, InvoiceItem

class InvoiceItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = InvoiceItem
        fields = '__all__'
        read_only_fields = ['id', 'total']

class InvoiceItemWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = InvoiceItem
        fields = ['id', 'description', 'quantity', 'unit_price', 'total']
        read_only_fields = ['id']
        extra_kwargs = {'total': {'required': False}}

    def validate(self, data):
        data['total'] = data.get('quantity', 1) * data.get('unit_price', 0)
        return data

class InvoiceSerializer(serializers.ModelSerializer):
    items = InvoiceItemSerializer(many=True, read_only=True)
    case_name = serializers.SerializerMethodField()
    client_name = serializers.SerializerMethodField()
    client_phone = serializers.SerializerMethodField()
    paid_amount = serializers.SerializerMethodField()
    remaining = serializers.SerializerMethodField()

    class Meta:
        model = Invoice
        fields = '__all__'
        read_only_fields = ['id', 'firm', 'created_by', 'created_at', 'updated_at']

    def get_case_name(self, obj):
        return obj.case.title if obj.case else None

    def get_client_name(self, obj):
        return obj.client.name if obj.client else None

    def get_client_phone(self, obj):
        return obj.client.phone if obj.client else None

    def get_paid_amount(self, obj):
        if obj.status == 'paid' and obj.paid_date:
            return float(obj.amount)
        return 0.0

    def get_remaining(self, obj):
        if obj.status == 'paid':
            return 0.0
        return float(obj.amount) - self.get_paid_amount(obj)

class InvoiceWriteSerializer(serializers.ModelSerializer):
    items_data = InvoiceItemWriteSerializer(many=True, required=False)

    class Meta:
        model = Invoice
        fields = ['id', 'client', 'case', 'number', 'amount', 'status', 'description',
                  'due_date', 'paid_date', 'payment_method', 'items_data']

    def create(self, validated_data):
        items_data = validated_data.pop('items_data', [])
        invoice = Invoice.objects.create(**validated_data)
        for item_data in items_data:
            InvoiceItem.objects.create(invoice=invoice, **item_data)
        return invoice

    def update(self, instance, validated_data):
        items_data = validated_data.pop('items_data', None)
        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        instance.save()
        if items_data is not None:
            instance.items.all().delete()
            for item_data in items_data:
                InvoiceItem.objects.create(invoice=instance, **item_data)
        return instance
