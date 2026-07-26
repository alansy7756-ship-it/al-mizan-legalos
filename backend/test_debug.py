import os, django, json
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()

from django.test import Client

c = Client()

def login(email, password):
    resp = c.post('/api/v1/auth/login/', 
        json.dumps({'email': email, 'password': password}),
        content_type='application/json')
    data = json.loads(resp.content)
    if resp.status_code != 200:
        print(f'Login failed for {email}: {data}')
        return None
    return data['access']

nizar_t = login('nizar@alawi.ye', 'nizar2026')
najm_t = login('ceo@alnajm.ye', 'najm2026')

auth_nizar = {'HTTP_AUTHORIZATION': f'Bearer {nizar_t}'}
auth_najm = {'HTTP_AUTHORIZATION': f'Bearer {najm_t}'}

# Check what clients nizar gets
resp = c.get('/api/v1/clients/', **auth_nizar)
data = json.loads(resp.content)
clients = data if isinstance(data, list) else data.get('results', data)
print(f'Nizar sees {len(clients)} clients')
for cl in clients:
    print(f'  Client #{cl["id"]}: {cl["name"]} (firm={cl.get("firm", "??")})')

print()

resp = c.get('/api/v1/clients/', **auth_najm)
data = json.loads(resp.content)
clients = data if isinstance(data, list) else data.get('results', data)
print(f'Najm sees {len(clients)} clients')
for cl in clients:
    print(f'  Client #{cl["id"]}: {cl["name"]} (firm={cl.get("firm", "??")})')

# Check UserViewSet
resp = c.get('/api/v1/auth/users/?page_size=50', **auth_nizar)
data = json.loads(resp.content)
users = data if isinstance(data, list) else data.get('results', data)
print(f'\nNizar sees {len(users)} users')
for u in users:
    print(f'  User #{u["id"]}: {u["email"]} firm={u.get("firm")} firm_id={u.get("firm_id")}')
