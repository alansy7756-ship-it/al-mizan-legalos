import os, sys
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
import django
django.setup()
from django.contrib.auth import get_user_model

User = get_user_model()

# Check all users
for u in User.objects.all():
    ok = u.check_password(u.username + '2026')
    print(f'{u.username:15s} email={u.email:25s} password_ok={ok} firm={u.firm_id} staff={u.is_staff}')
