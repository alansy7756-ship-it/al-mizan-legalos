from rest_framework import permissions, status, viewsets
from rest_framework.decorators import action, api_view, permission_classes
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from core.base_views import FirmScopedViewSet
from cases.models import Case, Session
from cases.serializers import CaseSerializer, SessionSerializer
from laws.models import Law
from laws.serializers import LawListSerializer
from firms.models import Firm
from firms.serializers import FirmSerializer
from invoices.models import Invoice
from .models import Client, Consultation
from .serializers import ClientSerializer, ClientLoginSerializer, ClientRegisterSerializer


class ClientViewSet(FirmScopedViewSet):
    model = Client
    serializer_class = ClientSerializer
    permission_classes = [permissions.IsAuthenticated]


@api_view(['POST'])
@permission_classes([permissions.AllowAny])
def client_login(request):
    serializer = ClientLoginSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    user = serializer.validated_data['user']
    client = serializer.validated_data['client']
    refresh = RefreshToken.for_user(user)
    return Response({
        'access': str(refresh.access_token),
        'refresh': str(refresh),
        'user': {
            'id': user.id,
            'name': client.name,
            'phone': user.phone,
            'role': user.role,
        },
        'client': {
            'id': client.id,
            'name': client.name,
            'phone': client.phone,
            'email': client.email,
            'firm_name': client.firm.name if client.firm else '',
            'firm_id': client.firm_id,
        }
    })


@api_view(['POST'])
@permission_classes([permissions.AllowAny])
def client_register(request):
    serializer = ClientRegisterSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    user = serializer.save()
    return Response({
        'message': 'تم التسجيل بنجاح. سيتم تفعيل حسابك بعد مراجعة الإدارة.',
        'user_id': user.id,
    }, status=status.HTTP_201_CREATED)


class ClientPortalViewSet(viewsets.ViewSet):
    permission_classes = [permissions.IsAuthenticated]

    def _get_client(self, user):
        try:
            return Client.objects.get(user=user)
        except Client.DoesNotExist:
            return None

    @action(detail=False, methods=['get'])
    def dashboard(self, request):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل مرتبط بهذا المستخدم'}, status=404)
        from django.utils import timezone
        
        cases_qs = Case.objects.filter(client=client)
        active_cases = cases_qs.filter(status='active').count()
        
        next_session = Session.objects.filter(case__client=client, date__gte=timezone.now()).order_by('date').first()
        pending_invoices = Invoice.objects.filter(client=client, status__in=['sent', 'overdue'])
        total_pending_balance = sum(inv.amount for inv in pending_invoices)
        unread_consultations = Consultation.objects.filter(client=client, status='pending').count()

        return Response({
            'active_cases_count': active_cases,
            'next_hearing': SessionSerializer(next_session).data if next_session else None,
            'pending_invoices_balance': str(total_pending_balance),
            'pending_invoices_count': pending_invoices.count(),
            'unread_consultations': unread_consultations,
        })

    @action(detail=False, methods=['get'])
    def profile(self, request):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        return Response(ClientSerializer(client).data)

    @action(detail=False, methods=['get'])
    def my_cases(self, request):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        cases = Case.objects.filter(client=client).select_related('client', 'assigned_to', 'firm')
        return Response(CaseSerializer(cases, many=True).data)

    @action(detail=False, methods=['get'])
    def my_sessions(self, request):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        sessions = Session.objects.filter(case__client=client).select_related('case', 'created_by')
        return Response(SessionSerializer(sessions, many=True).data)

    @action(detail=True, methods=['get'])
    def case_detail(self, request, pk=None):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        try:
            case = Case.objects.get(pk=pk, client=client)
            return Response(CaseSerializer(case).data)
        except Case.DoesNotExist:
            return Response({'error': 'القضية غير موجودة أو ليس لديك صلاحية الوصول إليها'}, status=403)

    @action(detail=True, methods=['get'])
    def timeline(self, request, pk=None):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        try:
            case = Case.objects.get(pk=pk, client=client)
        except Case.DoesNotExist:
            return Response({'error': 'القضية غير موجودة أو ليس لديك صلاحية الوصول إليها'}, status=403)
        
        sessions = Session.objects.filter(case=case).order_by('-date')
        documents = case.documents.all()
        invoices = case.invoices.all()
        
        return Response({
            'case': CaseSerializer(case).data,
            'stages_history': [
                {'stage': 'investigation', 'name': 'تحقيق', 'completed': case.stage != 'investigation'},
                {'stage': 'trial', 'name': 'محاكمة', 'completed': case.stage in ['appeal', 'execution', 'closed']},
                {'stage': 'appeal', 'name': 'استئناف', 'completed': case.stage in ['execution', 'closed']},
                {'stage': 'execution', 'name': 'تنفيذ', 'completed': case.stage == 'closed'},
            ],
            'sessions': SessionSerializer(sessions, many=True).data,
            'documents': [{'id': d.id, 'title': d.title, 'file': d.file.url if d.file else '', 'created_at': d.created_at} for d in documents],
            'invoices': [{'id': i.id, 'number': i.number, 'amount': str(i.amount), 'status': i.status} for i in invoices],
        })

    @action(detail=False, methods=['get', 'post'])
    def consultations(self, request):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        if request.method == 'GET':
            consults = Consultation.objects.filter(client=client)
            return Response([{
                'id': c.id, 'subject': c.subject, 'question': c.question, 'status': c.status, 'answer': c.answer, 'created_at': c.created_at
            } for c in consults])
        
        subject = request.data.get('subject')
        question = request.data.get('question')
        if not subject or not question:
            return Response({'error': 'الموضوع والسؤال مطلوبان'}, status=400)
        
        consult = Consultation.objects.create(
            firm=client.firm,
            client=client,
            subject=subject,
            question=question,
            status='pending'
        )
        return Response({
            'message': 'تم إرسال استشارتك بنجاح وسيتم الرد قريباً',
            'id': consult.id
        }, status=201)

    @action(detail=True, methods=['get'])
    def payment_instructions(self, request, pk=None):
        client = self._get_client(request.user)
        if not client:
            return Response({'error': 'لا يوجد ملف عميل'}, status=404)
        try:
            invoice = Invoice.objects.get(pk=pk, client=client)
        except Invoice.DoesNotExist:
            return Response({'error': 'الفاتورة غير موجودة'}, status=404)
        
        return Response({
            'invoice_id': invoice.id,
            'number': invoice.number,
            'amount': str(invoice.amount),
            'status': invoice.status,
            'gateways': {
                'kuraimi': {
                    'name': 'بنك الكريمي للتمويل الأصغر',
                    'account_number': '1234567890',
                    'account_name': 'مكتب ميزان القانوني',
                    'instruction': 'قم بالتحويل عبر تطبيق الكريمي أو الصراف ثم أرفق رقم الإيصال.'
                },
                'jawali': {
                    'name': 'موبايل موني - جوالي (يمن موبايل)',
                    'merchant_id': '998877',
                    'phone': '777123456',
                    'instruction': 'اتصل بـ *700# أو استخدم تطبيق جوالي للتحويل لرقم التاجر.'
                },
                'Jeeb': {
                    'name': 'جيب (Jeeb Digital Wallet)',
                    'wallet_id': 'JEB-998877',
                    'instruction': 'الدفع الفوري عبر محفظة جيب الرقمية.'
                },
                'fulosak': {
                    'name': 'فلوسك (Fulosak)',
                    'merchant_id': 'FLS-443322',
                    'instruction': 'الدفع عبر شبكة وكلاء فلوسك.'
                }
            }
        })


@api_view(['POST'])
@permission_classes([permissions.AllowAny])
def visitor_lookup(request):
    phone = request.data.get('phone', '')
    if not phone:
        return Response({'error': 'رقم الجوال مطلوب'}, status=400)
    client = Client.objects.filter(phone=phone, is_active=True).first()
    if client:
        return Response({
            'found': True,
            'client_name': client.name,
            'firm_name': client.firm.name if client.firm else '',
        })
    return Response({
        'found': False,
        'message': 'لم يتم العثور على حساب. سجل كزائر للاطلاع على الخدمات.'
    })


@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def public_laws(request):
    laws = Law.objects.filter(is_active=True).only('id', 'title', 'category', 'created_at')
    return Response(LawListSerializer(laws, many=True).data)


@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def public_firms(request):
    firms = Firm.objects.filter(is_active=True)
    return Response(FirmSerializer(firms, many=True).data)
