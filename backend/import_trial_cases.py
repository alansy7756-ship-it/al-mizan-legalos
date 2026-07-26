"""
سكربت شامل لاستيراد جميع قضايا المكتب التجريبي
يقرأ البيانات من جميع الملفات المتاحة ويضيفها إلى قاعدة البيانات
"""
import django, os, re
from datetime import datetime, date, time

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.contrib.auth import get_user_model
from django.utils import timezone
from firms.models import Firm
from clients.models import Client
from cases.models import Case, Session

User = get_user_model()

BASE_DIR = r'C:\Users\PC\Desktop\نظام ميزان القانوني العملاق\قضايا المكتب التجريبي'
USER_EMAIL = 'nizar@alawi.ye'
FIRM_NAME = 'مكتب المحامي نزار أحمد الإنسي'

firm = Firm.objects.get(name=FIRM_NAME)
user = User.objects.get(email=USER_EMAIL)

print(f'المكتب: {firm.name}')
print(f'المستخدم: {user.first_name} {user.last_name}')

# ──────────────────────────────────────
# 1. قضايا المكتب.docx
# ──────────────────────────────────────
def parse_docx_cases():
    from docx import Document
    path = os.path.join(BASE_DIR, 'قضايا المكتب.docx')
    if not os.path.exists(path): return []
    doc = Document(path)
    cases = []
    for table in doc.tables:
        for ri, row in enumerate(table.rows):
            if ri == 0: continue
            cells = [cell.text.strip() for cell in row.cells]
            if cells[0]:
                cases.append({
                    'number': cells[0],
                    'date_str': cells[1],
                    'plaintiff': cells[2].split('-')[0].strip() if '-' in cells[2] else cells[2],
                    'defendant': cells[3],
                    'court_judge': cells[4],
                    'case_type': cells[5],
                    'decision': cells[6],
                })
    return cases

# ──────────────────────────────────────
# 2. (جدول تفصيلي (تجاري.docx
# ──────────────────────────────────────
def parse_commercial_table():
    from docx import Document
    path = os.path.join(BASE_DIR, '(جدول تفصيلي (تجاري.docx')
    if not os.path.exists(path): return []
    doc = Document(path)
    table = doc.tables[0]
    seen = set()
    cases = []
    for ri, row in enumerate(table.rows):
        if ri < 2: continue
        cells = [cell.text.strip().replace('\n', ' | ') for cell in row.cells]
        key = (cells[0], cells[4], cells[5])
        if key not in seen and (cells[1] or cells[4]):
            seen.add(key)
            ref = cells[1]
            case_num = ''
            if ref and '(' in ref:
                case_num = ref.split(')')[0].strip('(').strip()
            cases.append({
                'number': case_num or f'CT-{len(cases)+1}',
                'ref': ref,
                'type': cells[2],
                'subject': cells[3],
                'first_party': cells[4],
                'second_party': cells[5],
                'notes': cells[6],
            })
    return cases

# ──────────────────────────────────────
# 3. المواعيد/ Excel sessions
# ──────────────────────────────────────
def parse_excel_sessions():
    from openpyxl import load_workbook
    sessions = []
    dir_path = os.path.join(BASE_DIR, 'المواعيد')
    if not os.path.exists(dir_path): return [], []

    cases_from_sessions = {}
    for fname in sorted(os.listdir(dir_path)):
        if not fname.endswith('.xlsx'): continue
        wb = load_workbook(os.path.join(dir_path, fname))
        ws = wb.active
        current_date = None
        for row in ws.iter_rows(min_row=10, max_row=ws.max_row, values_only=True):
            vals = [v.strip() if isinstance(v, str) else v for v in row]
            if isinstance(vals[0], str) and any(kw in vals[0] for kw in ['السبت','الأحد','الإثنين','الثلاثاء','الأربعاء']):
                m = re.search(r'(\d{1,4})[/\\](\d{1,2})[/\\](\d{2,4})', vals[0])
                if m:
                    d, mo, y = m.groups()
                    y = int(y) + 2000 if len(y) == 2 else int(y)
                    try:
                        current_date = date(int(y), int(mo), int(d))
                    except ValueError:
                        current_date = None
                continue
            if not isinstance(vals[0], (int, float)) or not vals[1]: continue
            fp = re.sub(r'\(بوكالتنا\)', '', str(vals[1])).replace('\n', ' | ').strip()
            sp = re.sub(r'\(بوكالتنا\)', '', str(vals[2]) if vals[2] else '').replace('\n', ' | ').strip()
            key = (fp, sp, vals[3] or '')
            if key not in cases_from_sessions:
                cases_from_sessions[key] = {
                    'first_party': fp, 'second_party': sp,
                    'court': vals[3] or '', 'judges': set(),
                    'sessions': [],
                }
            cases_from_sessions[key]['judges'].add(vals[4] or '')
            cases_from_sessions[key]['sessions'].append({
                'date': current_date, 'judge': vals[4] or '',
                'decision': str(vals[5] or '').replace('\n', ' | '),
                'source': fname,
            })
        wb.close()
    return list(cases_from_sessions.values()), len(sessions)

# ──────────────────────────────────────
# Helper: إنشاء عميل
# ──────────────────────────────────────
def make_client(name):
    name = re.sub(r'\(.*?\)', '', name).strip()
    name = name.replace('المدعي | ', '').replace('المدعى عليه', '').replace('المتهم', '')
    name = name.split(' | ')[0].strip()
    if not name or len(name) < 3: return None
    name = re.sub(r'\s+', ' ', name).strip()
    client, _ = Client.objects.get_or_create(firm=firm, name=name, defaults={'created_by': user})
    return client

# ──────────────────────────────────────
# Helper: إنشاء قضية
# ──────────────────────────────────────
def make_case(title, case_number, court, stage, client):
    return Case.objects.create(
        firm=firm, client=client, title=title,
        case_number=case_number, court=court,
        stage=stage, status='active',
        assigned_to=user, created_by=user,
    )

# ──────────────────────────────────────
# MAIN
# ──────────────────────────────────────
total_c = 0
total_s = 0

# --- استيراد قضايا المكتب.docx ---
for c in parse_docx_cases():
    client = make_client(c['plaintiff'])
    stage = 'trial'
    if 'استئناف' in c['case_type']: stage = 'appeal'
    elif 'تنفيذ' in c['case_type']: stage = 'execution'
    case = make_case(c['case_type'] or f'قضية {c["number"]}', c['number'], c['court_judge'], stage, client)
    total_c += 1

# --- استيراد (جدول تفصيلي (تجاري.docx ---
for c in parse_commercial_table():
    # Determine stage from type
    subject = c['subject'] or c['type'] or 'قضية'
    stage = 'trial'
    if any(kw in subject for kw in ['استئناف', 'استئناف']): stage = 'appeal'
    elif 'تنفيذ' in subject: stage = 'execution'
    elif 'جنائي' in c['type']: stage = 'investigation'
    elif 'تجارية' in c['type'] or 'تجاري' in c['type']: stage = 'trial'

    client = make_client(c['first_party'])
    court = c['type'] if 'محكمة' not in c['type'] else c['type']
    # Extract court name if present
    if 'محكمه' in c['type'] or 'محكمة' in c['type']:
        court = c['type']
    else:
        court = c['type']

    title = f"{subject} - {c['first_party'][:40]} ضد {c['second_party'][:40]}"
    case = make_case(title, c['number'], court, stage, client)
    total_c += 1
    print(f'  ✅ {case.case_number}: {title[:50]}...')

# --- استيراد الجلسات من Excel ---
excel_cases, _ = parse_excel_sessions()
for ec in excel_cases:
    client = make_client(ec['first_party'])
    title = f"{ec['first_party'][:40]} ضد {ec['second_party'][:40]}" if ec['second_party'] else f"قضية {ec['first_party'][:40]}"
    case = make_case(title, f'EXP-{firm.id}-{total_c+1:04d}', ec['court'], 'trial', client)
    total_c += 1
    for s in ec['sessions']:
        if not s['date']: continue
        sd = timezone.make_aware(datetime.combine(s['date'], time(9, 0)))
        Session.objects.create(
            case=case, date=sd, location=ec['court'],
            judge=s['judge'], outcome=s['decision'],
            notes=f'مصدر: {s["source"]}', created_by=user,
        )
        total_s += 1
    if len(ec['sessions']) > 0:
        print(f'  ✅ {case.case_number}: {title[:50]}... ({len(ec["sessions"])} جلسات)')

print(f'\nإجمالي: {total_c} قضية + {total_s} جلسة جديدة')
print(f'إجمالي قضايا المكتب: {Case.objects.filter(firm=firm).count()}')
print(f'إجمالي عملاء المكتب: {Client.objects.filter(firm=firm).count()}')
