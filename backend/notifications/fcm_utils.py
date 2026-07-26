import json
import logging
import requests
from django.conf import settings

logger = logging.getLogger(__name__)

def send_fcm_notification(fcm_token, title, body, data=None):
    """Send push notification via Firebase Cloud Messaging"""
    if not settings.FCM_SERVER_KEY:
        logger.warning('FCM_SERVER_KEY not configured')
        return False
    
    headers = {
        'Authorization': f'key={settings.FCM_SERVER_KEY}',
        'Content-Type': 'application/json',
    }
    
    message = {
        'to': fcm_token,
        'notification': {
            'title': title,
            'body': body,
            'sound': 'default',
            'badge': '1',
        },
        'data': data or {},
        'priority': 'high',
    }
    
    try:
        response = requests.post(
            'https://fcm.googleapis.com/fcm/send',
            headers=headers,
            json=message,
            timeout=10,
        )
        if response.status_code == 200:
            logger.info(f'FCM sent successfully to {fcm_token[:20]}...')
            return True
        else:
            logger.error(f'FCM failed: {response.status_code} - {response.text}')
            return False
    except requests.RequestException as e:
        logger.error(f'FCM request error: {e}')
        return False

def send_fcm_to_user(user, title, body, data=None):
    """Send push notification to all devices of a user"""
    from .models import DeviceToken
    tokens = DeviceToken.objects.filter(user=user, is_active=True)
    sent = 0
    for token in tokens:
        if send_fcm_notification(token.token, title, body, data):
            sent += 1
    return sent

def send_fcm_to_firm(firm, title, body, data=None, exclude_user=None):
    """Send push notification to all users in a firm"""
    from .models import DeviceToken
    qs = DeviceToken.objects.filter(user__firm=firm, is_active=True)
    if exclude_user:
        qs = qs.exclude(user=exclude_user)
    tokens = qs.values_list('token', flat=True).distinct()
    sent = 0
    for token in tokens:
        if send_fcm_notification(token, title, body, data):
            sent += 1
    return sent
