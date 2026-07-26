import os, django, json
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.test import Client

c = Client()

def login(client, email, password):
    resp = c.post('/api/v1/auth/login/', 
        json.dumps({'email': email, 'password': password}),
        content_type='application/json')
    data = json.loads(resp.content)
    assert resp.status_code == 200, f"Login failed for {email}: {data}"
    return data['access']

nizar_token = login(c, 'nizar@alawi.ye', 'nizar2026')
najm_token = login(c, 'ceo@alnajm.ye', 'najm2026')
adel_token = login(c, 'adel@alkholani.ye', 'adel2026')

auth = {
    'nizar': {'HTTP_AUTHORIZATION': f'Bearer {nizar_token}'},
    'najm': {'HTTP_AUTHORIZATION': f'Bearer {najm_token}'},
    'adel': {'HTTP_AUTHORIZATION': f'Bearer {adel_token}'},
}

PASS = 0
FAIL = 0

def check(name, condition, detail=''):
    global PASS, FAIL
    if condition:
        PASS += 1
        print(f'  PASS [{name}]')
    else:
        FAIL += 1
        print(f'  FAIL [{name}] {detail}')

# === CLIENT ISOLATION ===
for who in ['nizar', 'najm', 'adel']:
    resp = c.get('/api/v1/clients/', **auth[who])
    count = len(json.loads(resp.content))
    print(f'  {who} sees {count} clients')
print()

# === CASE ISOLATION ===
for who in ['nizar', 'najm', 'adel']:
    resp = c.get('/api/v1/cases/', **auth[who])
    count = len(json.loads(resp.content))
    print(f'  {who} sees {count} cases')
print()

# === TASK ISOLATION ===
for who in ['nizar', 'najm', 'adel']:
    resp = c.get('/api/v1/tasks/', **auth[who])
    count = len(json.loads(resp.content))
    print(f'  {who} sees {count} tasks')
print()

# === INVOICE ISOLATION ===
for who in ['nizar', 'najm', 'adel']:
    resp = c.get('/api/v1/invoices/', **auth[who])
    count = len(json.loads(resp.content))
    print(f'  {who} sees {count} invoices')
print()

# === USER ISOLATION (CRITICAL) ===
print('--- USER ISOLATION ---')
for who in ['nizar', 'najm', 'adel']:
    resp = c.get('/api/v1/auth/users/?page_size=50', **auth[who])
    data = json.loads(resp.content)
    users = data if isinstance(data, list) else data.get('results', [])
    emails = [u['email'] for u in users]
    print(f'  {who} sees {len(users)} users: {emails}')
    # Check no cross-firm data
    if who == 'najm':
        for u in users:
            check(f'najm user {u["email"]} in firm 2', u.get('firm') == 2 or u.get('firm_id') == 2, f'Got firm={u.get("firm", u.get("firm_id"))}')
    if who == 'adel':
        for u in users:
            check(f'adel user {u["email"]} in firm 3', u.get('firm') == 3 or u.get('firm_id') == 3, f'Got firm={u.get("firm", u.get("firm_id"))}')
print()

# === CROSS-FIRM ACCESS ===
print('--- CROSS-FIRM ACCESS ---')
# Try to access other firm's data by ID
resp = c.get('/api/v1/cases/1/', **auth['najm'])
check('najm access case 1', resp.status_code == 404, f'Got {resp.status_code}')

resp = c.get('/api/v1/clients/1/', **auth['adel'])
check('adel access client 1', resp.status_code == 404, f'Got {resp.status_code}')

resp = c.get('/api/v1/invoices/1/', **auth['nizar'])
# Nizar should see invoice 1 if it's his
check('nizar access invoice 1', resp.status_code in [200, 404], f'Got {resp.status_code}')
print()

# === CREATE WITH FIRM BINDING ===
print('--- CREATE WITH FIRM BINDING ---')
# Nizar creates a client
resp = c.post('/api/v1/clients/', 
    json.dumps({'name': 'عميل اختبار نهائي', 'phone': '777777777'}),
    content_type='application/json', **auth['nizar'])
if resp.status_code == 201:
    new_id = json.loads(resp.content)['id']
    check('nizar created client', True)
    
    # Najm should NOT see this client
    resp = c.get(f'/api/v1/clients/{new_id}/', **auth['najm'])
    check('najm cannot see nizar client', resp.status_code == 404, f'Got {resp.status_code}')
    
    # Delete it
    resp = c.delete(f'/api/v1/clients/{new_id}/', **auth['nizar'])
    check('nizar can delete own client', resp.status_code == 204, f'Got {resp.status_code}')
else:
    check('nizar create client', False, f'{resp.content}')
print()

print(f'========================================')
print(f'RESULTS: {PASS} passed, {FAIL} failed')
print(f'========================================')
