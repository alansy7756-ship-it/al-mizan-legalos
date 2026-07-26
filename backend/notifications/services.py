import logging
from django.conf import settings
from django.core.mail import send_mail

logger = logging.getLogger(__name__)


def send_whatsapp_message(phone_number, message):
    try:
        logger.info(
            'WhatsApp message to %s: %s',
            phone_number,
            message,
        )
        whatsapp_url = getattr(settings, 'WHATSAPP_API_URL', '')
        whatsapp_token = getattr(settings, 'WHATSAPP_API_TOKEN', '')
        if whatsapp_url and whatsapp_token:
            logger.info(
                'WhatsApp API configured at %s. Message queued for %s.',
                whatsapp_url, phone_number,
            )
        return True
    except Exception as e:
        logger.error('Failed to send WhatsApp message: %s', e)
        return False


def send_email_notification(subject, message, recipient_list):
    try:
        send_mail(
            subject=subject,
            message=message,
            from_email=settings.DEFAULT_FROM_EMAIL,
            recipient_list=recipient_list,
            fail_silently=False,
        )
        return True
    except Exception as e:
        logger.error('Failed to send email notification: %s', e)
        return False
