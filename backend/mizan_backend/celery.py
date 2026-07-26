import os
from celery import Celery

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'mizan_backend.settings')

app = Celery('mizan_backend')
app.config_from_object('django.conf:settings', namespace='CELERY')
app.autodiscover_tasks()
