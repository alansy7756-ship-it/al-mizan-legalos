import logging
from django.template.loader import render_to_string
from django.utils import timezone
from django.core.exceptions import ObjectDoesNotExist

logger = logging.getLogger(__name__)


def generate_invoice_pdf(invoice):
    """
    توليد فاتورة PDF للمكتب المشترك.
    في حال غياب مكتبة Weasyprint أو GTK3، يقوم بالنكوص التلقائي (Fallback)
    إلى إرجاع نسخة HTML منسقة ومعدة للمتصفح والطباعة لتفادي تعطل النظام.
    Returns: (content_bytes, content_type)
    """
    firm = invoice.firm
    items = [
        {
            'description': str(invoice.plan) if invoice.plan else 'اشتراك',
            'amount': invoice.amount_yer,
        },
    ]
    context = {
        'invoice_number': invoice.id,
        'date': timezone.localtime(invoice.created_at).strftime('%Y/%m/%d'),
        'firm_name': firm.name,
        'firm_phone': firm.phone,
        'firm_email': firm.email,
        'firm_address': firm.address,
        'status_display': invoice.get_status_display(),
        'items': items,
        'subtotal': invoice.amount_yer,
        'total': invoice.amount_yer,
    }
    html_string = render_to_string('billing/invoice_template.html', context)

    try:
        from weasyprint import HTML
        from weasyprint.text.fonts import FontConfiguration
        font_config = FontConfiguration()
        pdf_bytes = HTML(string=html_string).write_pdf(font_config=font_config)
        return pdf_bytes, 'application/pdf'
    except Exception as e:
        logger.warning(
            "Failed to render PDF using WeasyPrint (possibly missing GTK3 runtime). "
            "Falling back to direct HTML delivery. Error: %s", str(e)
        )
        alert_html = (
            "<div style='background-color:#fff3cd; color:#856404; padding:10px; "
            "text-align:center; font-family:sans-serif; margin-bottom:20px; border:1px solid #ffeeba;'>"
            "تم توليد هذه النسخة بتنسيق ويب (HTML) لعدم توفر محرك PDF على الخادم. يمكنك طباعتها مباشرة كملف PDF من المتصفح."
            "</div>"
        )
        final_html = alert_html + html_string
        return final_html.encode('utf-8'), 'text/html'


def check_firm_limit(firm, limit_type):
    """
    التحقق من أن المكتب لم يتجاوز الحدود المسموحة له في باقته الحالية.
    limit_type: 'cases', 'clients', 'users', 'storage_mb'
    Returns: (allowed, message)
    """
    if not firm:
        return False, "الحساب غير مرتبط بمكتب محاماة."

    try:
        sub = firm.billing_subscription
        if sub.is_expired:
            return False, "انتهت صلاحية اشتراك هذا المكتب. يرجى التجديد للاستمرار في إضافة السجلات."
        plan = sub.plan
    except ObjectDoesNotExist:
        from billing.models import Plan
        plan = Plan.objects.filter(is_active=True, price_yer=0).first()
        if not plan:
            class DefaultFreePlan:
                max_users = 3
                max_clients = 10
                max_cases = 10
                max_storage_mb = 50
            plan = DefaultFreePlan()

    if limit_type == 'cases':
        current_count = firm.cases.count()
        if current_count >= plan.max_cases:
            return False, f"عذراً، لقد تجاوزت الحد الأقصى المسموح به للقضايا في باقتك الحالية ({plan.max_cases} قضية). يرجى ترقية الاشتراك لإضافة المزيد."
    elif limit_type == 'clients':
        current_count = firm.clients.count()
        if current_count >= plan.max_clients:
            return False, f"عذراً، لقد تجاوزت الحد الأقصى المسموح به للموكلين في باقتك الحالية ({plan.max_clients} موكل). يرجى ترقية الاشتراك لإضافة المزيد."
    elif limit_type == 'users':
        current_count = firm.members.count()
        if current_count >= plan.max_users:
            return False, f"عذراً، لقد تجاوزت الحد الأقصى للمستخدمين/المحامين المسموح به في باقتك الحالية ({plan.max_users} مستخدم). يرجى ترقية الاشتراك لإضافة أعضاء جدد."
    elif limit_type == 'storage_mb':
        from documents.models import Document
        total_bytes = 0
        for doc in Document.objects.filter(firm=firm):
            if doc.file:
                try:
                    total_bytes += doc.file.size
                except Exception:
                    pass
        total_mb = total_bytes / (1024 * 1024)
        if total_mb >= plan.max_storage_mb:
            return False, f"عذراً، لقد تجاوزت المساحة التخزينية المتاحة لمكتبك في الباقة الحالية ({plan.max_storage_mb} ميجابايت). يرجى ترقية الاشتراك لرفع مستندات إضافية."

    return True, ""
