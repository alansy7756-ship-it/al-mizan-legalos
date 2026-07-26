from rest_framework import serializers
from .models import Case, Session

class SessionSerializer(serializers.ModelSerializer):
    case_title = serializers.SerializerMethodField()
    case_number = serializers.SerializerMethodField()

    class Meta:
        model = Session
        fields = '__all__'
        read_only_fields = ['id', 'created_by', 'created_at']

    def get_case_title(self, obj):
        return obj.case.title if obj.case else ''

    def get_case_number(self, obj):
        return obj.case.case_number if obj.case else ''

class CaseSerializer(serializers.ModelSerializer):
    sessions = SessionSerializer(many=True, read_only=True)

    class Meta:
        model = Case
        fields = '__all__'
        read_only_fields = ['id', 'firm', 'created_by', 'created_at', 'updated_at']
