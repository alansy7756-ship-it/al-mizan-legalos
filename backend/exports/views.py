from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from .utils import export_invoices_excel, export_cases_excel, export_clients_excel
from invoices.models import Invoice
from cases.models import Case
from clients.models import Client


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def export_invoices(request):
    if not request.user.firm:
        return Response({'error': 'No firm assigned'}, status=400)
    invoices = Invoice.objects.filter(firm=request.user.firm)
    fmt = request.query_params.get('type', 'xlsx')
    if fmt == 'csv':
        from .utils import export_to_csv
        headers = ['رقم الفاتورة', 'العميل', 'المبلغ', 'الحالة', 'تاريخ الإنشاء']
        rows = [(inv.id, inv.client.name if inv.client else '-', float(inv.amount), inv.status,
                 inv.created_at.strftime('%Y-%m-%d')) for inv in invoices]
        return export_to_csv(headers, rows, 'invoices.csv')
    return export_invoices_excel(invoices)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def export_cases(request):
    if not request.user.firm:
        return Response({'error': 'No firm assigned'}, status=400)
    cases = Case.objects.filter(firm=request.user.firm)
    fmt = request.query_params.get('type', 'xlsx')
    if fmt == 'csv':
        from .utils import export_to_csv
        headers = ['رقم القضية', 'الموكل', 'المحكمة', 'الموضوع', 'المرحلة', 'الحالة', 'تاريخ الرفع']
        rows = [(c.case_number, c.client.name if c.client else '-', c.court or '-', c.title or '-',
                 c.stage, c.status, c.created_at.strftime('%Y-%m-%d') if c.created_at else '-') for c in cases]
        return export_to_csv(headers, rows, 'cases.csv')
    return export_cases_excel(cases)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def export_clients(request):
    if not request.user.firm:
        return Response({'error': 'No firm assigned'}, status=400)
    clients = Client.objects.filter(firm=request.user.firm)
    fmt = request.query_params.get('type', 'xlsx')
    if fmt == 'csv':
        from .utils import export_to_csv
        headers = ['الاسم', 'رقم الهاتف', 'البريد', 'تاريخ التسجيل']
        rows = [(c.name, c.phone or '-', c.email or '-',
                 c.created_at.strftime('%Y-%m-%d') if c.created_at else '-') for c in clients]
        return export_to_csv(headers, rows, 'clients.csv')
    return export_clients_excel(clients)
