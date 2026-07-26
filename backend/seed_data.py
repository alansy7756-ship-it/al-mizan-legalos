"""
بذرة البيانات الأولية - المنصة القانونية اليمنية
يشمل 3 مكاتب محاماة مع مستخدمين وبيانات تجريبية
"""
import django; import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.contrib.auth import get_user_model
from firms.models import Firm
from clients.models import Client
from cases.models import Case, Session
from tasks.models import Task
from invoices.models import Invoice, InvoiceItem
from datetime import date, datetime
from django.utils import timezone

User = get_user_model()

# ============ حذف بيانات قديمة ============
print("جاري حذف البيانات القديمة...")
Firm.objects.all().delete()

# ============ إنشاء المكاتب ============
print("جاري إنشاء المكاتب...")

firm1 = Firm.objects.create(
    name='مكتب المحامي نزار أحمد الإنسي',
    license_number='2024/001',
    address='صنعاء - شارع الزبيري - بجانب مجمع المحاكم',
    phone='777111001',
    email='nizar@alawi.ye',
    subscription='premium',
    max_users=10,
)
firm2 = Firm.objects.create(
    name='مكتب النجم للمحاماة والاستشارات',
    license_number='2024/002',
    address='عدن - شارع المعلا - برج النجم',
    phone='777222002',
    email='info@alnajm.ye',
    subscription='basic',
    max_users=5,
)
firm3 = Firm.objects.create(
    name='مكتب المحامي عادل الخولاني',
    license_number='2023/015',
    address='تعز - شارع جمال - قرب البنك المركزي',
    phone='777333003',
    email='adel@alkholani.ye',
    subscription='premium',
    max_users=10,
)
print(f"  تم إنشاء {Firm.objects.count()} مكاتب")

# ============ إنشاء المستخدمين ============
print("جاري إنشاء المستخدمين...")

users_data = [
    # (username, email, password, role, first_name, last_name, firm)
    ('nizar', 'nizar@alawi.ye', 'nizar2026', 'lead_lawyer', 'نزار', 'الإنسي', firm1),
    ('ahmed_nizar', 'ahmed@alawi.ye', 'ahmed2026', 'trainee', 'أحمد', 'نزار', firm1),
    ('sara_nizar', 'sara@alawi.ye', 'sara2026', 'engineer', 'سارة', 'نزار', firm1),
    
    ('najm_ceo', 'ceo@alnajm.ye', 'najm2026', 'lead_lawyer', 'خالد', 'النجم', firm2),
    ('najm_lawyer', 'lawyer@alnajm.ye', 'najm2026', 'engineer', 'مروان', 'النجم', firm2),
    
    ('adel', 'adel@alkholani.ye', 'adel2026', 'lead_lawyer', 'عادل', 'الخولاني', firm3),
    ('fahd_adel', 'fahd@alkholani.ye', 'fahd2026', 'engineer', 'فهد', 'الخولاني', firm3),
]

created_users = []
for username, email, pw, role, first, last, firm in users_data:
    u, created = User.objects.get_or_create(
        username=username,
        defaults={
            'email': email, 'role': role,
            'first_name': first, 'last_name': last,
            'firm': firm, 'is_active': True,
        }
    )
    if created:
        u.set_password(pw)
        u.save()
    created_users.append(u)
    print(f"  {first} {last} (@{username}) - {firm.name}")

# Admin user
try:
    admin = User.objects.get(username='admin')
    admin.firm = firm1
    admin.role = 'lead_lawyer'
    admin.save()
except User.DoesNotExist:
    admin = User.objects.create_superuser('admin', 'admin@mizan.com', 'mizan2026')
    admin.firm = firm1
    admin.role = 'lead_lawyer'
    admin.save()

# ============ إنشاء العملاء ============
print("جاري إنشاء العملاء...")

firm1_clients = [
    Client(firm=firm1, name='أحمد علي محمد', phone='771111111', email='ahmed@email.com',
           address='صنعاء - حدة', id_number='1010101010', created_by=created_users[0]),
    Client(firm=firm1, name='محمد عبدالله صالح', phone='771111112', email='mohamed@email.com',
           address='صنعاء - التحرير', id_number='1010101011', created_by=created_users[0]),
    Client(firm=firm1, name='فاطمة حسن يحيى', phone='771111113', email='fatma@email.com',
           address='صنعاء - الروضة', id_number='1010101012', created_by=created_users[0]),
    Client(firm=firm1, name='عبدالرحمن عمر', phone='771111114', email='abdorahman@email.com',
           address='صنعاء - مذبح', id_number='1010101013', created_by=created_users[0], notes='قضية أرض'),
    Client(firm=firm1, name='نورة أحمد قاسم', phone='771111115', email='noura@email.com',
           address='صنعاء - سعوان', id_number='1010101014', created_by=created_users[0]),
]
Client.objects.bulk_create(firm1_clients)

firm2_clients = [
    Client(firm=firm2, name='سالم محمد باحاج', phone='772222221', email='salm@email.com',
           address='عدن - خور مكسر', id_number='2020202020', created_by=created_users[3]),
    Client(firm=firm2, name='علي حسين فضل', phone='772222222', email='ali@email.com',
           address='عدن - الشيخ عثمان', id_number='2020202021', created_by=created_users[3]),
    Client(firm=firm2, name='مريم عبدالملك', phone='772222223', email='maryam@email.com',
           address='عدن - المنصورة', id_number='2020202022', created_by=created_users[3]),
]
Client.objects.bulk_create(firm2_clients)

firm3_clients = [
    Client(firm=firm3, name='يحيى محمد عبدالله', phone='773333331', email='yahya@email.com',
           address='تعز - صينة', id_number='3030303030', created_by=created_users[5]),
    Client(firm=firm3, name='أسماء عبدالرحمن', phone='773333332', email='asma@email.com',
           address='تعز - جبل جرة', id_number='3030303031', created_by=created_users[5]),
    Client(firm=firm3, name="طلال ناصر علي", phone='773333333', email='talai@email.com',
           address='تعز - الحصب', id_number='3030303032', created_by=created_users[5]),
    Client(firm=firm3, name='هدى محمد غالب', phone='773333334', email='huda@email.com',
           address='تعز - كلابة', id_number='3030303033', created_by=created_users[5]),
]
Client.objects.bulk_create(firm3_clients)
print(f"  {Client.objects.count()} عملاء إجمالي")

# ============ إنشاء القضايا ============
print("جاري إنشاء القضايا...")

now = timezone.now()

case1 = Case.objects.create(
    firm=firm1, client=firm1_clients[0], title='قضية أرض - منطقة حدة',
    case_number='1446/1', court='محكمة غرب الأمانة', stage='trial',
    status='active', assigned_to=created_users[0], created_by=created_users[0],
)
case2 = Case.objects.create(
    firm=firm1, client=firm1_clients[1], title='نزاع تجاري - شركة اليمن',
    case_number='1446/2', court='المحكمة التجارية', stage='investigation',
    status='active', assigned_to=created_users[1], created_by=created_users[0],
)
case3 = Case.objects.create(
    firm=firm1, client=firm1_clients[2], title='قضية أحوال شخصية',
    case_number='1445/15', court='محكمة غرب الأمانة', stage='appeal',
    status='active', assigned_to=created_users[0], created_by=created_users[0],
)
case4 = Case.objects.create(
    firm=firm1, client=firm1_clients[3], title='قضية تعويض - حادث سير',
    case_number='1446/5', court='محكمة شرق الأمانة', stage='trial',
    status='active', assigned_to=created_users[2], created_by=created_users[0],
)

case5 = Case.objects.create(
    firm=firm2, client=firm2_clients[0], title='نزاع إيجار - عمارة المعلا',
    case_number='1446/10', court='محكمة عدن الابتدائية', stage='trial',
    status='active', assigned_to=created_users[3], created_by=created_users[3],
)
case6 = Case.objects.create(
    firm=firm2, client=firm2_clients[1], title='قضية شيك بدون رصيد',
    case_number='1446/11', court='محكمة عدن الابتدائية', stage='investigation',
    status='pending', assigned_to=created_users[4], created_by=created_users[3],
)

case7 = Case.objects.create(
    firm=firm3, client=firm3_clients[0], title='قضية ميراث - أسرة آل عبدالله',
    case_number='1445/30', court='محكمة تعز الابتدائية', stage='execution',
    status='active', assigned_to=created_users[5], created_by=created_users[5],
)
case8 = Case.objects.create(
    firm=firm3, client=firm3_clients[1], title='نزاع حدود - قطعة أرض صينة',
    case_number='1446/20', court='محكمة تعز الابتدائية', stage='investigation',
    status='active', assigned_to=created_users[5], created_by=created_users[5],
)

# ============ إنشاء الجلسات ============
Session.objects.create(case=case1, date=now - timezone.timedelta(days=30),
    location='محكمة غرب الأمانة - قاعة 3', judge='القاضي أحمد عبدالله',
    notes='تم تأجيل الجلسة', outcome='تأجيل', created_by=created_users[0])
Session.objects.create(case=case1, date=now + timezone.timedelta(days=15),
    location='محكمة غرب الأمانة - قاعة 3', judge='القاضي أحمد عبدالله',
    notes='جلسة المرافعة', created_by=created_users[0])

# ============ إنشاء المهام ============
Task.objects.create(firm=firm1, title='تحضير مذكرة لقضية أرض حدة',
    description='كتابة مذكرة دفاع للموكل أحمد علي', status='in_progress',
    priority='high', assigned_to=created_users[0], case=case1,
    due_date=date(2026, 6, 15), created_by=created_users[0])
Task.objects.create(firm=firm1, title='مراجعة مستندات القضية التجارية',
    description='مراجعة العقد والمرفقات', status='todo',
    priority='medium', assigned_to=created_users[1], case=case2,
    due_date=date(2026, 6, 20), created_by=created_users[0])
Task.objects.create(firm=firm1, title='حجز جلسة جديدة',
    description='التواصل مع المحكمة لحجز جلسة', status='todo',
    priority='low', assigned_to=created_users[1], case=case1,
    due_date=date(2026, 6, 10), created_by=created_users[2])

Task.objects.create(firm=firm2, title='جمع مستندات الإيجار',
    description='توثيق عقد الإيجار والإيصالات', status='in_progress',
    priority='high', assigned_to=created_users[3], case=case5,
    due_date=date(2026, 6, 12), created_by=created_users[3])
Task.objects.create(firm=firm2, title='تقديم لائحة دعوى',
    description='إعداد وتقديم لائحة دعوى الشيك', status='todo',
    priority='urgent', assigned_to=created_users[4], case=case6,
    due_date=date(2026, 6, 5), created_by=created_users[3])

Task.objects.create(firm=firm3, title='إنهاء إجراءات التنفيذ',
    description='متابعة تنفيذ حكم الميراث', status='in_progress',
    priority='high', assigned_to=created_users[5], case=case7,
    due_date=date(2026, 6, 25), created_by=created_users[5])

# ============ إنشاء الفواتير ============
inv1 = Invoice.objects.create(firm=firm1, client=firm1_clients[0], case=case1,
    number='INV-2026-001', amount=200000, status='sent',
    description='أتعاب تمهيدية - قضية أرض حدة',
    due_date=date(2026, 7, 1), created_by=created_users[0])
InvoiceItem.objects.create(invoice=inv1, description='أتعاب رفع دعوى', quantity=1, unit_price=100000, total=100000)
InvoiceItem.objects.create(invoice=inv1, description='أتعاب تمثيل قانوني', quantity=1, unit_price=100000, total=100000)

inv2 = Invoice.objects.create(firm=firm1, client=firm1_clients[1], case=case2,
    number='INV-2026-002', amount=150000, status='draft',
    description='أتعاب القضية التجارية',
    due_date=date(2026, 7, 15), created_by=created_users[0])
InvoiceItem.objects.create(invoice=inv2, description='استشارات قانونية', quantity=3, unit_price=30000, total=90000)
InvoiceItem.objects.create(invoice=inv2, description='صياغة عقود', quantity=1, unit_price=60000, total=60000)

inv3 = Invoice.objects.create(firm=firm2, client=firm2_clients[0], case=case5,
    number='INV-2026-001', amount=100000, status='paid',
    description='أتعاب نزاع إيجار', paid_date=date(2026, 5, 20),
    due_date=date(2026, 6, 1), created_by=created_users[3])
InvoiceItem.objects.create(invoice=inv3, description='أتعاب رفع دعوى', quantity=1, unit_price=100000, total=100000)

inv4 = Invoice.objects.create(firm=firm3, client=firm3_clients[0], case=case7,
    number='INV-2026-001', amount=350000, status='sent',
    description='أتعاب قضية ميراث - المرحلة الأولى',
    due_date=date(2026, 7, 30), created_by=created_users[5])
InvoiceItem.objects.create(invoice=inv4, description='أتعاب تمهيدية', quantity=1, unit_price=150000, total=150000)
InvoiceItem.objects.create(invoice=inv4, description='أتعاب تمثيل أمام المحكمة', quantity=2, unit_price=100000, total=200000)

print(f"  {Case.objects.count()} قضايا")
print(f"  {Task.objects.count()} مهام")
print(f"  {Invoice.objects.count()} فواتير")
print(f"  {InvoiceItem.objects.count()} بنود فواتير")

# ============ ملخص ============
print("\n" + "="*50)
print("تم إنشاء بيانات البداية بنجاح!")
print("="*50)
print(f"\n📋 المكاتب: {Firm.objects.count()}")
print(f"👤 المستخدمون: {User.objects.count()}")
print(f"👥 العملاء: {Client.objects.count()}")
print(f"📁 القضايا: {Case.objects.count()}")
print(f"📋 المهام: {Task.objects.count()}")
print(f"💰 الفواتير: {Invoice.objects.count()}")
print(f"\n🔑 حسابات الدخول:")
for u in created_users:
    print(f"  {u.first_name} {u.last_name} → {u.username} / {u.username}2026 ← مكتب: {u.firm.name}")
print(f"\n  مدير النظام → admin / mizan2026 ← مكتب: {firm1.name}")
