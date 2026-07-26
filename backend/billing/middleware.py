from django.http import JsonResponse
from django.core.exceptions import ObjectDoesNotExist
from django.utils import timezone
import logging

logger = logging.getLogger(__name__)

EXEMPT_PREFIXES = (
    '/api/v1/auth/',
    '/api/v1/billing/',
    '/api/v1/firms/my/',
    '/api/v1/laws/',
    '/api/v1/statistics/',
    '/api/v1/search/',
    '/api/v1/ai/',
    '/api/docs/',
    '/api/schema/',
    '/admin/',
)


class SubscriptionMiddleware:
    """
    Middleware للتحقق من صلاحية اشتراك المكتب القانوني.
    يوقف عمليات الإضافة والتعديل والحذف عند انتهاء الاشتراك.
    المهندسون (engineers) مستثنون دائماً من هذا التحقق.
    """
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        if not request.user.is_authenticated:
            return self.get_response(request)

        path = request.path_info

        # تمرير المسارات المستثناة دائماً
        if any(path.startswith(prefix) for prefix in EXEMPT_PREFIXES):
            return self.get_response(request)

        # طلبات القراءة فقط دائماً مسموحة
        if request.method == 'GET':
            return self.get_response(request)

        # المهندسون (مشرفو المنصة) لا يخضعون لقيود الاشتراك
        user_role = getattr(request.user, 'role', None)
        if user_role == 'engineer' or getattr(request.user, 'is_superuser', False):
            return self.get_response(request)

        firm = getattr(request.user, 'firm', None)
        if not firm:
            return self.get_response(request)

        try:
            subscription = firm.billing_subscription
            if subscription.is_expired:
                days_overdue = (timezone.now() - subscription.end_date).days
                logger.warning(
                    "Subscription expired for firm '%s' (id=%s). "
                    "Days overdue: %d. User: %s attempted %s %s",
                    firm.name, firm.id, days_overdue,
                    request.user.email, request.method, path
                )
                return JsonResponse({
                    'detail': (
                        f'عذراً، انتهت صلاحية اشتراك مكتب "{firm.name}" منذ {days_overdue} يوم. '
                        'يرجى التجديد للاستمرار في عمليات الإضافة والتعديل.'
                    ),
                    'code': 'subscription_expired',
                    'days_overdue': days_overdue,
                    'firm_name': firm.name,
                    'renew_url': '/billing/plans/',
                }, status=403)
        except ObjectDoesNotExist:
            logger.warning(
                "No active subscription found for firm '%s' (id=%s). User: %s attempted %s %s",
                firm.name, firm.id, request.user.email, request.method, path
            )
            return JsonResponse({
                'detail': (
                    f'لم يتم العثور على اشتراك فعال لمكتب "{firm.name}". '
                    'يرجى تفعيل باقة الاشتراك للاستمرار.'
                ),
                'code': 'no_subscription',
                'firm_name': firm.name,
                'subscribe_url': '/billing/plans/',
            }, status=403)
        except Exception as e:
            logger.error(
                "SubscriptionMiddleware unexpected error for firm '%s': %s",
                getattr(firm, 'name', 'unknown'), str(e),
                exc_info=True
            )

        return self.get_response(request)
