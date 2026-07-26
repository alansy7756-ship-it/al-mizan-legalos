import os, django, json
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')
django.setup()
from django.test import Client

c = Client()

# Login as nizar
resp = c.post('/api/v1/auth/login/', 
    json.dumps({'email': 'nizar@alawi.ye', 'password': 'nizar2026'}),
    content_type='application/json')
data = json.loads(resp.content)
token = data['access']
auth = {'HTTP_AUTHORIZATION': f'Bearer {token}'}

# Test options
for path in ['/api/v1/clients/', '/api/v1/cases/', '/api/v1/tasks/', '/api/v1/invoices/', '/api/v1/auth/users/']:
    resp = c.options(path, **auth)
    if resp.status_code == 200:
        allowed = json.loads(resp.content).get('actions', {}).keys()
        print(f'{path}: allowed={list(allowed)}')
    else:
        print(f'{path}: status={resp.status_code}')

# Try POST directly
resp = c.post('/api/v1/clients/', 
    json.dumps({'name': 'Test', 'phone': '777777777'}),
    content_type='application/json', **auth)
print(f'\nPOST /api/v1/clients/: status={resp.status_code}')
if resp.status_code != 201:
    print(f'Response: {json.loads(resp.content)}')
