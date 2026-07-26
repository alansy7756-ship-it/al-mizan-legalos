import django
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from firms.models import ActivationCode

# Generate some unique test activation codes
codes_to_create = [
    ('TRIAL-1MONTH-GOLD', 1),   # 1 month duration
    ('TRIAL-1YEAR-GOLD', 12),   # 12 months duration
    ('TRIAL-5YEAR-GOLD', 60),   # 60 months duration
]

print("=== GENERATING ACTIVATION CODES ===")
for code_str, months in codes_to_create:
    code, created = ActivationCode.objects.get_or_create(
        code=code_str,
        defaults={'duration_months': months}
    )
    status = "Created" if created else "Already exists"
    print(f"Code: {code.code} | Duration: {code.duration_months} months | Status: {status}")
