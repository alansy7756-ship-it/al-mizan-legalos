from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.db.models import Count, Sum
from django.utils import timezone
from datetime import timedelta


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def firm_statistics(request):
    """إحصائيات شاملة للمكتب"""
    if not request.user.firm:
        return Response({'error': 'No firm assigned'}, status=400)

    firm = request.user.firm
    now = timezone.now()

    # Cases
    total_cases = firm.cases.count()
    active_cases = firm.cases.filter(status='active').count()
    closed_cases = firm.cases.filter(status='closed').count()

    # Cases by stage
    cases_by_stage = firm.cases.values('stage').annotate(count=Count('id'))

    # Clients
    total_clients = firm.clients.count()
    new_clients_30d = firm.clients.filter(created_at__gte=now - timedelta(days=30)).count()

    # Invoices
    total_invoices = firm.invoices.count()
    paid_invoices = firm.invoices.filter(status='paid').count()
    sent_invoices = firm.invoices.filter(status='sent').count()
    overdue_invoices = firm.invoices.filter(status='overdue').count()

    total_revenue = firm.invoices.filter(status='paid').aggregate(
        Sum('amount')
    )['amount__sum'] or 0
    pending_revenue = firm.invoices.filter(status='sent').aggregate(
        Sum('amount')
    )['amount__sum'] or 0

    # Revenue by month (last 12 months)
    monthly_revenue = []
    for i in range(12):
        month_start = (now.replace(day=1) - timedelta(days=30 * i)).replace(day=1)
        if i == 0:
            month_end = now
        else:
            month_end = (month_start + timedelta(days=32)).replace(day=1)
        rev = firm.invoices.filter(
            status='paid',
            created_at__gte=month_start,
            created_at__lt=month_end,
        ).aggregate(Sum('amount'))['amount__sum'] or 0
        monthly_revenue.append({
            'month': month_start.strftime('%Y-%m'),
            'revenue': float(rev),
        })

    # Tasks
    total_tasks = firm.tasks.count()
    completed_tasks = firm.tasks.filter(status='done').count()

    # Users (related_name='members' on User.firm)
    total_users = firm.members.count()

    return Response({
        'cases': {
            'total': total_cases,
            'active': active_cases,
            'closed': closed_cases,
            'by_stage': list(cases_by_stage),
        },
        'clients': {
            'total': total_clients,
            'new_last_30_days': new_clients_30d,
        },
        'invoices': {
            'total': total_invoices,
            'paid': paid_invoices,
            'sent': sent_invoices,
            'overdue': overdue_invoices,
            'total_revenue': float(total_revenue),
            'pending_revenue': float(pending_revenue),
            'monthly_revenue': monthly_revenue,
        },
        'tasks': {
            'total': total_tasks,
            'completed': completed_tasks,
        },
        'users': {
            'total': total_users,
        },
    })


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def system_statistics(request):
    """إحصائيات النظام (للمهندس فقط)"""
    if request.user.role != 'engineer':
        return Response({'error': 'Unauthorized'}, status=403)

    from firms.models import Firm
    from accounts.models import User
    from cases.models import Case

    now = timezone.now()

    total_firms = Firm.objects.count()
    active_firms = Firm.objects.filter(is_active=True).count()
    total_users = User.objects.count()
    total_cases = Case.objects.count()
    active_cases = Case.objects.filter(status='active').count()

    # Firms by plan
    firms_by_plan = Firm.objects.values('subscription').annotate(count=Count('id'))

    # Revenue by month (all firms)
    from invoices.models import Invoice
    system_monthly_revenue = []
    for i in range(12):
        month_start = (now.replace(day=1) - timedelta(days=30 * i)).replace(day=1)
        if i == 0:
            month_end = now
        else:
            month_end = (month_start + timedelta(days=32)).replace(day=1)
        rev = Invoice.objects.filter(
            status='paid',
            created_at__gte=month_start,
            created_at__lt=month_end,
        ).aggregate(Sum('amount'))['amount__sum'] or 0
        system_monthly_revenue.append({
            'month': month_start.strftime('%Y-%m'),
            'revenue': float(rev),
        })

    return Response({
        'firms': {
            'total': total_firms,
            'active': active_firms,
            'by_plan': list(firms_by_plan),
        },
        'users': {
            'total': total_users,
        },
        'cases': {
            'total': total_cases,
            'active': active_cases,
        },
        'revenue': {
            'monthly': system_monthly_revenue,
        },
    })
