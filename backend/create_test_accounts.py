import django
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.contrib.auth import get_user_model
from firms.models import Firm
from clients.models import Client
from cases.models import Case

User = get_user_model()

firm, _ = Firm.objects.get_or_create(
    name='المكتب التجريبي',
    defaults={
        'license_number': 'TRIAL-001',
        'phone': '777000000',
        'email': 'trial@mizan.ye',
        'subscription': 'premium',
        'is_active': True,
        'max_users': 20,
    }
)
print(f'Firm: {firm.name} id={firm.id}')

lawyer, _ = User.objects.get_or_create(
    email='lawyer@trial.ye',
    defaults={
        'username': 'lawyer_trial',
        'phone': '777000001',
        'role': 'lead_lawyer',
        'firm': firm,
        'is_active': True,
        'first_name': 'أحمد',
        'last_name': 'المحامي',
    }
)
lawyer.set_password('trial2026')
lawyer.save()
print('Lead Lawyer: lawyer@trial.ye / trial2026')

trainee, _ = User.objects.get_or_create(
    email='trainee@trial.ye',
    defaults={
        'username': 'trainee_trial',
        'phone': '777000002',
        'role': 'trainee',
        'firm': firm,
        'is_active': True,
        'first_name': 'خالد',
        'last_name': 'المتدرب',
    }
)
trainee.set_password('trial2026')
trainee.save()
print('Trainee: trainee@trial.ye / trial2026')

client_user, _ = User.objects.get_or_create(
    email='client@trial.ye',
    defaults={
        'username': 'client_trial',
        'phone': '777000003',
        'role': 'client',
        'firm': firm,
        'is_active': True,
        'first_name': 'سعيد',
        'last_name': 'العميل',
    }
)
client_user.set_password('trial2026')
client_user.save()
print('Client User: client@trial.ye / trial2026')

client_profile, _ = Client.objects.get_or_create(
    phone='777000003',
    defaults={
        'name': 'سعيد العميل',
        'firm': firm,
        'email': 'client@trial.ye',
        'is_active': True,
        'user': client_user,
    }
)
print(f'Client Profile: {client_profile.name}')

visitor, _ = User.objects.get_or_create(
    email='visitor@trial.ye',
    defaults={
        'username': 'visitor_trial',
        'phone': '777000004',
        'role': 'client',
        'firm': None,
        'is_active': True,
        'first_name': 'زائر',
        'last_name': 'تجريبي',
    }
)
visitor.set_password('trial2026')
visitor.save()
print('Visitor: visitor@trial.ye / trial2026')

print()
print('=== ALL ACCOUNTS ===')
print('Login page (email/password):')
print('  Lead Lawyer: lawyer@trial.ye / trial2026')
print('  Trainee:     trainee@trial.ye / trial2026')
print('  Visitor:     visitor@trial.ye / trial2026')
print()
print('Client login (phone/password):')
print('  Client:      777000003 / trial2026')
