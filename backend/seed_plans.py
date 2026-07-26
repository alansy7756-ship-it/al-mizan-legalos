#!/usr/bin/env python
import os, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from billing.models import Plan

plans_data = [
    {"name": "الباقة الشهرية", "duration": "monthly", "price_yer": 3000, "max_users": 5, "max_clients": 50, "max_cases": 100, "max_storage_mb": 500, "description": "مناسبة للمكاتب الصغيرة – تجديد شهري تلقائي"},
    {"name": "الباقة السنوية", "duration": "yearly", "price_yer": 20000, "max_users": 15, "max_clients": 200, "max_cases": 500, "max_storage_mb": 2000, "description": "الأكثر اختياراً – توفير 33% مقارنة بالشهري"},
    {"name": "باقة 5 سنوات", "duration": "five_years", "price_yer": 100000, "max_users": 50, "max_clients": 1000, "max_cases": 5000, "max_storage_mb": 10000, "description": "للمكاتب الكبيرة – أقل من 1,667 ريال شهرياً"},
]

for p in plans_data:
    obj, created = Plan.objects.get_or_create(
        name=p["name"],
        defaults=p
    )
    print(f"  {'[+]' if created else '[-]'} {p['name']}: {p['price_yer']} ريال/{p['duration']}")

print(f"\nإجمالي الخطط: {Plan.objects.count()}")
