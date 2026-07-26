import os
os.environ['DJANGO_SETTINGS_MODULE'] = 'mizan_backend.settings'
import django
django.setup()
from django.contrib.auth import get_user_model
from firms.models import Firm
User = get_user_model()

# Link ceo@alnajm.ye to Al-Najm firm
ceo = User.objects.filter(email='ceo@alnajm.ye').first()
najm_firm = Firm.objects.filter(id=26).first()
if ceo and najm_firm:
    ceo.firm = najm_firm
    ceo.save()
    print(f'Linked ceo@alnajm.ye to {najm_firm.name}')

# Link adel@alkholani.ye to Al-Kholani firm
adel = User.objects.filter(email='adel@alkholani.ye').first()
kholani_firm = Firm.objects.filter(id=27).first()
if adel and kholani_firm:
    adel.firm = kholani_firm
    adel.save()
    print(f'Linked adel@alkholani.ye to {kholani_firm.name}')

# Verify
for u in User.objects.filter(firm_id__isnull=False):
    print(f'{u.email} -> {u.firm.name if u.firm else "None"}')
