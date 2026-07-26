from django.template.response import TemplateResponse
from django.contrib.admin.views.decorators import staff_member_required
from django.db.models import Count, Sum
from django.utils import timezone
from datetime import timedelta
from firms.models import Firm
from accounts.models import User
from cases.models import Case
from clients.models import Client
from tasks.models import Task
from billing.models import Plan, Subscription, Invoice, PaymentCode

@staff_member_required
def dashboard(request):
    now = timezone.now()
    month_ago = now - timedelta(days=30)

    context = {
        'pending_payments': PaymentCode.objects.filter(status='pending').count(),
        'total_firms': Firm.objects.count(),
        'active_firms': Firm.objects.filter(is_active=True).count(),
        'total_users': User.objects.count(),
        'total_cases': Case.objects.count(),
        'open_cases': Case.objects.filter(status__in=['new', 'in_progress']).count(),
        'total_clients': Client.objects.count(),
        'total_tasks': Task.objects.count(),
        'overdue_tasks': Task.objects.filter(status='pending', due_date__lt=now).count(),
        'plans': Plan.objects.annotate(sub_count=Count('subscription')),
        'recent_firms': Firm.objects.order_by('-created_at')[:10],
        'expiring_subscriptions': Subscription.objects.filter(end_date__lt=now + timedelta(days=7), end_date__gt=now),
        'total_revenue': Invoice.objects.filter(status='paid').aggregate(Sum('amount_yer'))['amount_yer__sum'] or 0,
        'monthly_revenue': Invoice.objects.filter(status='paid', paid_at__gte=month_ago).aggregate(Sum('amount_yer'))['amount_yer__sum'] or 0,
        'now': now,
    }
    return TemplateResponse(request, 'admin_dashboard/dashboard.html', context)
