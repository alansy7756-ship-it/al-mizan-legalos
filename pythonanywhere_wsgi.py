import os
import sys

# ⚙️ غيّر هذا إلى اسم مستخدم PythonAnywhere الخاص بك
PA_USER = "YOUR_USERNAME"

path = f'/home/{PA_USER}/mizan-backend/backend'
if path not in sys.path:
    sys.path.append(path)

os.environ['DJANGO_SETTINGS_MODULE'] = 'mizan_backend.settings'
os.environ['DJANGO_ALLOWED_HOSTS'] = f'{PA_USER}.pythonanywhere.com'
os.environ['DJANGO_DEBUG'] = 'False'
os.environ['DJANGO_SECRET_KEY'] = 'django-insecure-z!envek!ygw%^elgtg3bas(25lsm4)ao$2%8&k@5dk3cmb3l-&'

from django.core.wsgi import get_wsgi_application
application = get_wsgi_application()
