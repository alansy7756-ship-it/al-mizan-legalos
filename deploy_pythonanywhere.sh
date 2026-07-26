#!/bin/bash
# ============================================
#  سكربت النشر السريع على PythonAnywhere
#  للاستخدام داخل Bash Console في PythonAnywhere
# ============================================

# !! غيّر هذا إلى اسم المستخدم الخاص بك في PythonAnywhere !!
PA_USER="YOUR_USERNAME"

echo "============================================"
echo "  نشر الميزان القانوني على PythonAnywhere"
echo "============================================"

# 1. تثبيت الحزم
echo "[1/6] تثبيت الحزم..."
cd ~/mizan-backend/backend
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# 2. إعداد قاعدة البيانات
echo "[2/6] ترحيل قاعدة البيانات..."
python manage.py migrate --run-syncdb

# 3. جمع الملفات الثابتة
echo "[3/6] جمع الملفات الثابتة..."
python manage.py collectstatic --noinput

# 4. إنشاء البيانات الافتراضية
echo "[4/6] إنشاء بيانات تجريبية..."
echo "
from accounts.models import User
# إنشاء المشرف
if not User.objects.filter(email='admin@mizan.com').exists():
    User.objects.create_superuser('admin@mizan.com', 'admin', 'mizan2026')
    print('✅ admin@mizan.com created')
" | python manage.py shell

# 5. تعبئة الخطط والبيانات
echo "[5/6] تعبئة الخطط..."
python seed_plans.py 2>/dev/null || echo "خطأ في fill الخطط"

# 6. إعداد WSGI
echo "[6/6] إعداد WSGI..."
cat > ~/wsgi.py << PYEOF
import os
import sys

path = '/home/${PA_USER}/mizan-backend/backend'
if path not in sys.path:
    sys.path.append(path)

os.environ['DJANGO_SETTINGS_MODULE'] = 'mizan_backend.settings'
os.environ['DJANGO_ALLOWED_HOSTS'] = '${PA_USER}.pythonanywhere.com'
os.environ['DJANGO_DEBUG'] = 'False'
os.environ['DJANGO_SECRET_KEY'] = 'django-insecure-z!envek!ygw%^elgtg3bas(25lsm4)ao\$2%8\&k@5dk3cmb3l-&'

from django.core.wsgi import get_wsgi_application
application = get_wsgi_application()
PYEOF

echo ""
echo "============================================"
echo "  ✅ تم التجهيز!"
echo "--------------------------------------------"
echo ""
echo "  الآن اذهب إلى Web tab في PythonAnywhere:"
echo "  1. اضغط 'Add a new web app'"
echo "  2. اختر 'Manual configuration' → 'Python 3.10'"
echo "  3. في 'Code':"
echo "     - WSGI: ~/wsgi.py"
echo "     - Working directory: ~/mizan-backend/backend"
echo "  4. في 'Static files':"
echo "     - /static/ → ~/mizan-backend/backend/staticfiles/"
echo "     - /media/ → ~/mizan-backend/backend/media/"
echo "  5. اضغط 'Reload'"
echo ""
echo "  🎉 الموقع: https://${PA_USER}.pythonanywhere.com"
echo "  🎉 المشرف: https://${PA_USER}.pythonanywhere.com/admin/"
echo "============================================"
