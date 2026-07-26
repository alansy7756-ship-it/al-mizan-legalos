import os
os.environ['DJANGO_SETTINGS_MODULE'] = 'mizan_backend.settings'
import django
django.setup()
from django.contrib.auth import get_user_model
from firms.models import Firm
User = get_user_model()

firm = Firm.objects.filter(id=26).first()
print(f'Firm: {firm.name if firm else "Not found"}')

users = User.objects.filter(firm_id=26)
print(f'Users linked to firm 26: {users.count()}')
for u in users:
    print(f'  - {u.email} (role: {u.role})')

ceo = User.objects.filter(email='ceo@alnajm.ye').first()
if ceo:
    print(f'ceo@alnajm.ye: firm_id={ceo.firm_id}, role={ceo.role}')
