import hashlib
import hmac
import json
from django.utils import timezone


def sign_document(document, user):
    content = f"{document.id}:{document.title}:{document.firm_id}:{user.id}:{timezone.now().isoformat()}"
    signature = hmac.new(
        key=str(user.id).encode(),
        msg=content.encode(),
        digestmod=hashlib.sha256
    ).hexdigest()
    return signature


def verify_signature(document, signature, user):
    expected = sign_document(document, user)
    return hmac.compare_digest(expected, signature)
