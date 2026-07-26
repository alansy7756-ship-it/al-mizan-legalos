from celery import shared_task
from django.utils import timezone
from datetime import timedelta
import logging

logger = logging.getLogger(__name__)


@shared_task
def create_auto_backup():
    try:
        from .models import BackupLog
        now = timezone.now()
        BackupLog.objects.create(
            status='pending',
            notes=f'تلقائي - {now.strftime("%Y-%m-%d %H:%M")}',
        )
        return f'Backup created at {now}'
    except Exception as e:
        logger.error("Auto backup task failed: %s", e)
        return f'Backup failed: {e}'


@shared_task
def cleanup_old_logs():
    try:
        cutoff = timezone.now() - timedelta(days=90)
        from audit.models import AuditLog
        deleted, _ = AuditLog.objects.filter(created_at__lt=cutoff).delete()
        logger.info("Cleaned up %d old audit logs", deleted)
        return f'Cleaned up {deleted} old audit logs'
    except Exception as e:
        logger.error("Cleanup logs task failed: %s", e)
        return f'Cleanup failed: {e}'


@shared_task
def send_reminders():
    """
    مهمة يومية: تُرسل إشعارات داخلية ورسائل بريد إلكتروني
    للمكاتب التي ستنتهي اشتراكاتها خلال 7 أيام.
    """
    try:
        from billing.models import Subscription
        from notifications.models import Notification
        from notifications.services import send_email_notification
        threshold = timezone.now() + timedelta(days=7)
        expiring = Subscription.objects.select_related('firm', 'plan').filter(
            end_date__lte=threshold,
            end_date__gte=timezone.now(),
        )
        count = 0
        for sub in expiring:
            firm = sub.firm
            days_left = (sub.end_date - timezone.now()).days
            for user in firm.members.all():
                Notification.objects.get_or_create(
                    firm=firm,
                    user=user,
                    type='subscription_expiry',
                    related_id=str(sub.id),
                    defaults={
                        'title': f'تنبيه: اشتراكك ينتهي خلال {days_left} أيام',
                        'message': (
                            f'اشتراك مكتب "{firm.name}" - الباقة: {sub.plan.name} '
                            f'سينتهي بتاريخ {sub.end_date.strftime("%Y-%m-%d")}. '
                            'يرجى التجديد مسبقاً لتجنب الانقطاع.'
                        ),
                        'link': '/billing/plans/',
                    }
                )
            if firm.email:
                send_email_notification(
                    f'تجديد الاشتراك - {firm.name}',
                    f'باقي {days_left} أيام على انتهاء اشتراك مكتب {firm.name}. يرجى التجديد.',
                    [firm.email],
                )
            count += 1
        logger.info("Sent subscription expiry reminders to %d firms", count)
        return f'Sent reminders to {count} firms'
    except Exception as e:
        logger.error("send_reminders task failed: %s", e, exc_info=True)
        return f'Reminders failed: {e}'
