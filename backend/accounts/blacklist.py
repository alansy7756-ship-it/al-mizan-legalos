from rest_framework_simplejwt.tokens import RefreshToken, OutstandingToken
from rest_framework_simplejwt.exceptions import TokenError
from django.utils import timezone

def blacklist_token(refresh_token_str):
    """Blacklist a refresh token"""
    try:
        token = RefreshToken(refresh_token_str)
        token.blacklist()
        return True
    except TokenError:
        return False

def blacklist_all_user_tokens(user):
    """Blacklist all refresh tokens for a user"""
    tokens = OutstandingToken.objects.filter(user=user)
    count = tokens.count()
    for token in tokens:
        try:
            token.blacklist()
        except TokenError:
            pass
    return count
