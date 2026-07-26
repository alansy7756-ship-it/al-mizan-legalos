from django.db.models.signals import post_save
from django.dispatch import receiver
from .models import Notification
from cases.models import Case
from tasks.models import Task
from invoices.models import Invoice
import logging

logger = logging.getLogger(__name__)


@receiver(post_save, sender=Case)
def notify_case_created(sender, instance, created, **kwargs):
    if created:
        users = instance.firm.members.exclude(id=instance.created_by.id)
        for user in users:
            Notification.objects.create(
                firm=instance.firm,
                user=user,
                type='case_created',
                title=f"قضية جديدة: {instance.title}",
                message=f"تم إضافة قضية جديدة برقم {instance.case_number} بواسطة {instance.created_by.get_full_name()}",
                link=f"/cases/{instance.id}",
                related_id=str(instance.id),
            )


@receiver(post_save, sender=Task)
def notify_task_assigned(sender, instance, created, **kwargs):
    if created and instance.assigned_to:
        Notification.objects.create(
            firm=instance.firm,
            user=instance.assigned_to,
            type='task_due',
            title=f"مهمة جديدة: {instance.title}",
            message=f"تم إسناد مهمة لك: {instance.description[:200]}",
            link=f"/tasks/{instance.id}",
            related_id=str(instance.id),
        )


@receiver(post_save, sender=Notification)
def auto_send_push(sender, instance, created, **kwargs):
    """إرسال إشعار Push عبر FCM عند إنشاء إشعار جديد. لا يوقف العملية إذا فشل FCM."""
    if created:
        try:
            from .fcm_utils import send_fcm_to_user
            data = {
                'type': instance.type,
                'related_id': instance.related_id or '',
            }
            send_fcm_to_user(
                instance.user,
                instance.title,
                instance.message,
                data=data,
            )
        except Exception as e:
            logger.error("Failed to send FCM push for notification %s: %s", instance.id, e)


# ===== إشعارات الاشتراك =====
try:
    from billing.models import Subscription

    @receiver(post_save, sender=Subscription)
    def notify_subscription_activated(sender, instance, created, **kwargs):
        """إشعار أعضاء المكتب عند تفعيل الاشتراك أو التجديد."""
        if created:
            verb = "تفعيل"
        else:
            verb = "تجديد"

        try:
            users = instance.firm.members.all()
            for user in users:
                Notification.objects.create(
                    firm=instance.firm,
                    user=user,
                    type='subscription_renewed',
                    title=f"تم {verb} الاشتراك",
                    message=f"تم {verb} اشتراك مكتب {instance.firm.name} - الباقة: {instance.plan.name}. صالح حتى: {instance.end_date.strftime('%Y-%m-%d')}",
                    link="/billing/",
                    related_id=str(instance.id),
                )
        except Exception as e:
            logger.error("Failed to send subscription notification: %s", e)
except ImportError:
    pass
