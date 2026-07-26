"""
سكربت إنشاء المكتب التجريبي الشامل ("المكتب التجريبي للمحاماة")
ينشئ:
1. مكتب تجريبي مفعّل بكامل الصلاحيات برتبة enterprise
2. محامي أصيل (رئيسي): lawyer@demo.com / demo2026
3. 10 متدربين: trainee1@demo.com .. trainee10@demo.com / demo2026
4. 70 عميلاً (50 نشط، 20 غير نشط) مع حسابات دخول بالهاتف (770000001 .. 770000070 / demo2026)
5. 100 قضية موزعة على العملاء والمتدربين بمختلف المراحل والمحاكم
6. جلسات ومهمات وفواتير وافية لاختبار أداء وحجم النظام
"""
import os, sys, random
from datetime import date, datetime, timedelta

import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.contrib.auth.hashers import make_password
from django.contrib.auth import get_user_model
from django.utils import timezone
from firms.models import Firm
from clients.models import Client
from cases.models import Case, Session
from tasks.models import Task
from invoices.models import Invoice, InvoiceItem
from billing.models import Plan, Subscription

User = get_user_model()

HASHED_PW = make_password('demo2026')

print("=" * 60)
print("🚀 بدء إنشاء 'المكتب التجريبي للمحاماة' بكامل الصلاحيات والبيانات...")
print("=" * 60)

# 1. إنشاء/تحديث المكتب
firm, created = Firm.objects.get_or_create(
    name='المكتب التجريبي للمحاماة',
    defaults={
        'license_number': '2026/DEMO-999',
        'address': 'صنعاء - شارع الخمسين - برج التجربة والتميز',
        'phone': '770000000',
        'email': 'lawyer@demo.com',
        'subscription': 'enterprise',
        'max_users': 100,
        'is_active': True,
        'is_activated': True,
        'subscription_end_date': date(2035, 12, 31),
    }
)
if not created:
    firm.subscription = 'enterprise'
    firm.max_users = 100
    firm.is_active = True
    firm.is_activated = True
    firm.subscription_end_date = date(2035, 12, 31)
    firm.save()

print(f"✅ المكتب: {firm.name} (مفعّل حتى 2035، أقصى مستخدمين: 100)")

# إنشاء خطة واشتراك في جدول Billing إن وُجد
plan, _ = Plan.objects.get_or_create(
    name='الباقة الماسية الشاملة',
    defaults={
        'duration': 'five_years',
        'price_yer': 100000,
        'max_users': 100,
        'max_clients': 1000,
        'max_cases': 5000,
        'max_storage_mb': 50000,
    }
)
Subscription.objects.update_or_create(
    firm=firm,
    defaults={
        'plan': plan,
        'start_date': date(2025, 1, 1),
        'end_date': date(2035, 12, 31),
        'is_trial': False,
        'auto_renew': True,
    }
)

# 2. إنشاء المحامي الأصيل (رئيسي)
lead_lawyer, _ = User.objects.get_or_create(
    username='lawyer_demo',
    defaults={
        'email': 'lawyer@demo.com',
        'first_name': 'المحامي الأصيل',
        'last_name': 'التجريبي',
        'role': 'lead_lawyer',
        'phone': '770000000',
        'firm': firm,
        'is_active': True,
        'password': HASHED_PW,
    }
)
lead_lawyer.password = HASHED_PW
lead_lawyer.firm = firm
lead_lawyer.role = 'lead_lawyer'
lead_lawyer.is_active = True
lead_lawyer.save()
print(f"✅ المحامي الأصيل: lawyer@demo.com / demo2026")

# 3. إنشاء 10 متدربين
trainees = []
for i in range(1, 11):
    username = f'trainee{i}_demo'
    email = f'trainee{i}@demo.com'
    t, _ = User.objects.get_or_create(
        username=username,
        defaults={
            'email': email,
            'first_name': f'متدرب {i}',
            'last_name': 'تجريبي',
            'role': 'trainee',
            'phone': f'77000010{i:02d}',
            'firm': firm,
            'is_active': True,
            'password': HASHED_PW,
        }
    )
    t.password = HASHED_PW
    t.firm = firm
    t.role = 'trainee'
    t.is_active = True
    t.save()
    trainees.append(t)

print(f"✅ تم إنشاء 10 متدربين (trainee1@demo.com .. trainee10@demo.com / demo2026)")

# 4. أسماء وقوائم لتوليد بيانات واقعية
FIRST_NAMES = ['محمد', 'أحمد', 'علي', 'عبدالله', 'حسين', 'صالح', 'حسن', 'عبدالرحمن', 'يحيى', 'خالد', 'فاطمة', 'نورة', 'مريم', 'أسماء', 'زينب', 'منى', 'عمار', 'طلال', 'منصور', 'صادق']
LAST_NAMES = ['الهمداني', 'الإنسي', 'الخولاني', 'السنحاني', 'الريمي', 'الظفاري', 'المعمري', 'الشبواني', 'الحيمي', 'الحداي', 'العدني', 'التعزي', 'الحضرمي', 'الكبتي', 'البعداني', 'العامري']
COURTS = [
    'محكمة غرب الأمانة الابتدائية',
    'محكمة شرق الأمانة الابتدائية',
    'المحكمة التجارية الابتدائية بالأمانة',
    'محكمة همدان الابتدائية',
    'محكمة سنحان الابتدائية',
    'محكمة استئناف أمانة العاصمة - الشعبة المدنية الأولى',
    'محكمة استئناف أمانة العاصمة - الشعبة التجارية',
    'محكمة الأموال العامة',
]
CASE_TYPES = [
    ('مدني/دعوى بصحة ونفاذ عقد بيع أرض', 'trial'),
    ('نزاع تجاري حول توريد بضائع وشراكة', 'trial'),
    ('قسمة تركة ومستحقات إرث عائلي', 'trial'),
    ('دعوى إخلاء عين مؤجرة ودفع المتأخرات', 'trial'),
    ('استئناف حكم مدني بملكية عقار', 'appeal'),
    ('نزاع حدود وأطيان زراعية', 'trial'),
    ('شكوى سب وقذف وافتراء إلكتروني', 'investigation'),
    ('تنفيذ حكم قضائي باقتضاء مبلغ مالي', 'execution'),
    ('دعوى فسخ عقد مقاولة وتعويض عن أضرار', 'trial'),
    ('مطالبة بمستحقات حافلة ونقل تجاري', 'trial'),
    ('حجز تحفظي على أرصدة وسيارات', 'investigation'),
    ('استئناف قرار عدم اختصاص محكمة', 'appeal'),
]
JUDGES = ['القاضي أحمد الخبي', 'القاضي مالك الحداد', 'القاضي عادل رزاز', 'القاضي فاتن الشاهري', 'القاضي سوسن المتوكل', 'القاضي جميل القباطي', 'القاضي ياسر السماوي']

# 5. إنشاء 70 عميل (50 نشط، 20 غير نشط)
print("👥 جاري إنشاء 70 عميلاً مع حسابات دخول للبوابة...")
clients = []
for i in range(1, 71):
    is_active = (i <= 50)
    phone = f'770000{i:03d}'
    name = f"{FIRST_NAMES[(i-1) % len(FIRST_NAMES)]} {FIRST_NAMES[(i*3) % len(FIRST_NAMES)]} {LAST_NAMES[(i*2) % len(LAST_NAMES)]}"
    
    c_user, _ = User.objects.get_or_create(
        username=f'client_{phone}',
        defaults={
            'email': f'client{i}@demo.com',
            'first_name': name.split(' ')[0],
            'last_name': ' '.join(name.split(' ')[1:]),
            'role': 'client',
            'phone': phone,
            'firm': firm,
            'is_active': is_active,
            'password': HASHED_PW,
        }
    )
    c_user.password = HASHED_PW
    c_user.firm = firm
    c_user.role = 'client'
    c_user.phone = phone
    c_user.is_active = is_active
    c_user.save()

    client, _ = Client.objects.get_or_create(
        firm=firm,
        phone=phone,
        defaults={
            'name': name,
            'email': f'client{i}@demo.com',
            'address': f'صنعاء - منطقة {(i%10)+1}',
            'id_number': f'101000{i:04d}',
            'is_active': is_active,
            'user': c_user,
            'created_by': lead_lawyer,
        }
    )
    clients.append(client)

active_clients_count = Client.objects.filter(firm=firm, is_active=True).count()
inactive_clients_count = Client.objects.filter(firm=firm, is_active=False).count()
print(f"✅ العملاء: {active_clients_count} عميل نشط + {inactive_clients_count} عميل غير نشط/وهمي (إجمالي: {len(clients)})")

# 6. إنشاء 100 قضية
print("📁 جاري إنشاء 100 قضية واقعية وتربيطها بالأطراف والمتدربين...")
cases_to_create = []
now = timezone.now()

# مسح القضايا القديمة للمكتب التجريبي لتفادي التكرار إذا أُعيد تشغيل السكربت
Case.objects.filter(firm=firm).delete()

for i in range(1, 101):
    client = clients[(i - 1) % len(clients)]
    case_type_title, default_stage = CASE_TYPES[(i - 1) % len(CASE_TYPES)]
    court = COURTS[(i - 1) % len(COURTS)]
    opponent = f"{FIRST_NAMES[(i*5) % len(FIRST_NAMES)]} {LAST_NAMES[(i*7) % len(LAST_NAMES)]}"
    
    assigned_lawyer = lead_lawyer if (i % 3 == 0) else trainees[(i - 1) % 10]
    
    if i % 10 == 0:
        status = 'closed'
        stage = 'closed'
    elif i % 7 == 0:
        status = 'pending'
        stage = default_stage
    elif i % 15 == 0:
        status = 'archived'
        stage = 'closed'
    else:
        status = 'active'
        stage = default_stage

    case_num = f"1446/{i:03d}"
    full_title = f"{case_type_title} (الموكل: {client.name} ضد {opponent})"

    cases_to_create.append(Case(
        firm=firm,
        client=client,
        title=full_title,
        case_number=case_num,
        court=court,
        stage=stage,
        status=status,
        description=f"تفاصيل القضية رقم {case_num}: مرفوعة أمام {court} بموضوع {case_type_title}. الموكل: {client.name}، الخصم: {opponent}.",
        assigned_to=assigned_lawyer,
        created_by=lead_lawyer,
    ))

cases = Case.objects.bulk_create(cases_to_create)

print("📅 جاري إنشاء الجلسات والمهمات والفواتير...")
sessions_to_create = []
tasks_to_create = []
invoices_to_create = []

for i, case in enumerate(cases, 1):
    assigned_lawyer = case.assigned_to
    client = case.client
    case_num = case.case_number

    # إنشاء جلسات
    for s_idx in range(2):
        days_offset = (s_idx - 1) * 15 + (i % 5)
        sess_date = now + timedelta(days=days_offset)
        sessions_to_create.append(Session(
            case=case,
            date=sess_date,
            location=case.court,
            judge=JUDGES[i % len(JUDGES)],
            notes=f"جلسة رقم {s_idx+1} للقضية {case_num}",
            outcome="تأجيل للاطلاع وإحضار البينات" if days_offset > 0 else "تم تقديم المذكرة والرد",
            created_by=assigned_lawyer,
        ))

    # مهمات
    if case.status == 'active':
        tasks_to_create.append(Task(
            firm=firm,
            title=f"تحضير مذكرة للقضية {case_num}",
            description=f"كتابة وتدقيق لائحة الدفاع أو الدعوى للقضية {case_num}",
            status='in_progress' if i % 2 == 0 else 'todo',
            priority='high' if i % 3 == 0 else 'medium',
            assigned_to=assigned_lawyer,
            case=case,
            due_date=date.today() + timedelta(days=(i % 15) + 1),
            created_by=lead_lawyer,
        ))

    # فواتير
    if i <= 35:
        inv_status = 'paid' if i % 2 == 0 else 'sent'
        amount = 150000 + (i * 5000)
        invoices_to_create.append(Invoice(
            firm=firm,
            client=client,
            case=case,
            number=f"INV-2026-{i:03d}",
            amount=amount,
            status=inv_status,
            description=f"أتعاب ومصاريف التقاضي - القضية {case_num}",
            due_date=date.today() + timedelta(days=30),
            paid_date=date.today() if inv_status == 'paid' else None,
            payment_method='cash' if inv_status == 'paid' else '',
            created_by=lead_lawyer,
        ))

Session.objects.bulk_create(sessions_to_create)
Task.objects.bulk_create(tasks_to_create)
created_invoices = Invoice.objects.bulk_create(invoices_to_create)

inv_items = []
for inv in created_invoices:
    inv_items.append(InvoiceItem(
        invoice=inv,
        description="أتعاب تمثيل وتدقيق قانوني",
        quantity=1,
        unit_price=float(inv.amount) * 0.7,
        total=float(inv.amount) * 0.7
    ))
    inv_items.append(InvoiceItem(
        invoice=inv,
        description="رسوم ومصاريف محكمة ومستندات",
        quantity=1,
        unit_price=float(inv.amount) * 0.3,
        total=float(inv.amount) * 0.3
    ))
InvoiceItem.objects.bulk_create(inv_items)

total_cases_count = Case.objects.filter(firm=firm).count()
total_sessions_count = Session.objects.filter(case__firm=firm).count()
total_tasks_count = Task.objects.filter(firm=firm).count()
total_invoices_count = Invoice.objects.filter(firm=firm).count()

print("=" * 60)
print("📊 ملخص 'المكتب التجريبي للمحاماة':")
print(f"  🏢 اسم المكتب: {firm.name} (الباقة: الماسية Enterprise - مفعّل)")
print(f"  👑 المحامي الأصيل: lawyer@demo.com | كلمة المرور: demo2026")
print(f"  📚 المتدربون (10): trainee1@demo.com .. trainee10@demo.com | كلمة المرور: demo2026")
print(f"  👥 العملاء (70): 50 عميل نشط + 20 عميل غير نشط")
print(f"     دخول العملاء بالهاتف: 770000001 .. 770000070 | كلمة المرور: demo2026")
print(f"  📁 القضايا: {total_cases_count} قضية")
print(f"  📅 الجلسات: {total_sessions_count} جلسة")
print(f"  📋 المهمات: {total_tasks_count} مهمة")
print(f"  💰 الفواتير: {total_invoices_count} فاتورة")
print("=" * 60)
print("✨ اكتمل تجهيز المكتب التجريبي بنجاح وبأقصى أداء!")
