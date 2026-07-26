# 🚀 خارطة الطريق التنفيذية لنقل "ميزان القانوني" إلى الإنتاج التجاري
**Production-Ready Roadmap — النسخة v1.0 الكاملة**

> **تاريخ الإصدار:** 9 يوليو 2026  
> **الهدف:** جعل النظام جاهزًا للبيع التجاري وإطلاق الإصدار الأول (v1.0 Stable)  
> **الجمهور المستهدف:** المكاتب القانونية اليمنية (محامون، متدربون، موكلون)  
> **نموذج الإيرادات:** Freemium — Basic (500 YER/شهر), Premium (3,000 YER/شهر), 5 Years (100,000 YER)

---

## 🗺️ فهرس المحتويات
1. [المرحلة 0: التشخيص الكامل والفحص الشامل](#0)
2. [المرحلة 1: التحصين الأمني (Security Hardening) — 7 أيام](#1)
3. [المرحلة 2: البنية التحتية والنشر (Infrastructure & Deployment) — 10 أيام](#2)
4. [المرحلة 3: تكييف النظام للسوق اليمني (Yemen Market Fit) — 8 أيام](#3)
5. [المرحلة 4: إكمال الميزات الناقصة (Feature Completion) — 5 أيام](#4)
6. [المرحلة 5: الاختبارات الشاملة (Testing) — 7 أيام](#5)
7. [المرحلة 6: التوثيق والتدريب (Documentation & Training) — 3 أيام](#6)
8. [المرحلة 7: الإطلاق والتسويق (Launch & Marketing) — 5 أيام](#7)
9. [المرحلة 8: التطوير المستقبلي لما بعد الإطلاق (Post-Launch)](#8)
10. [الملاحق: تفاصيل تقنية لكل ملف في المشروع](#appendices)

---

## <a name="0"></a>المرحلة 0: التشخيص الكامل والفحص الشامل (Day 0-1)

### 0.1 تشغيل الفحص الأمني على Django
```bash
cd backend
python manage.py check --deploy
python manage.py check --deploy --fail-level WARNING
```
**ما سنبحث عنه:**
- `SECRET_KEY` مكشوفة في settings.py
- `DEBUG=True` في الإنتاج
- `ALLOWED_HOSTS = ['*']` — خطر هجمات Host Header
- عدم وجود `SECURE_SSL_REDIRECT`
- `SESSION_COOKIE_SECURE` و `CSRF_COOKIE_SECURE` غير مفعلة
- `SECURE_HSTS_*` غير مفعلة
- `X_FRAME_OPTIONS` غير مضبوطة

### 0.2 فحص جميع ملفات Python بحثًا عن أسرار مكشوفة
```bash
# بحث عن مفاتيح API مكشوفة
rg -i "api.key\|api_secret\|sk-[a-zA-Z0-9]\{20,\}\|openai\|secret_key" --type py --no-filename
# بحث عن أكواد صلبة Hardcoded credentials
rg "password\|passwd\|pwd\|secret\|token.*=" --type py -i
```

### 0.3 فحص جميع ملفات Dart بحثًا عن أسرار مكشوفة
```bash
cd yemen_legal_platform
rg -i "api.key\|api_secret\|token.*=.*['\"]\|openai\|password" --type dart
```

### 0.4 جرد كامل للـ 25+ ثغرة أمنية معروفة (من audit سابق)
ملف `SECURITY_AUDIT.md` سيُنشأ يسجل كل ثغرة مع:
- موقعها (ملف + سطر)
- درجة الخطورة (Critical/High/Medium/Low)
- خطوات الإصلاح
- أولوية الإصلاح

### 0.5 جرد الـ Dependencies للتحديث
```bash
cd backend
pip list --outdated
cd ../yemen_legal_platform
flutter pub outdated
```

---

## <a name="1"></a>المرحلة 1: التحصين الأمني (Security Hardening) — 7 أيام

### 1.1 نقل الأسرار إلى .env (يوم 1)

**الملف المستهدف:** `backend/mizan_backend/settings.py`

#### خطوات التنفيذ بالتفصيل:
1. تثبيت `django-environ`:
   ```bash
   pip install django-environ
   ```
2. إضافته إلى `requirements.txt`

3. في أعلى `settings.py`، إضافة:
   ```python
   import environ
   env = environ.Env()
   environ.Env.read_env(os.path.join(BASE_DIR.parent, '.env'))  # اقرأ من جذر المشروع
   ```

4. نقل كل سر إلى `.env`:
   ```env
   # .env (في جذر المشروع - مضاف إلى .gitignore)
   DEBUG=False
   SECRET_KEY=generate-a-new-50-char-key-here-abcdef1234567890abcdef1234567890abcdef12
   DJANGO_ALLOWED_HOSTS=mizan.ye,www.mizan.ye,api.mizan.ye,almizanlawl.pythonanywhere.com
   DATABASE_URL=postgres://mizan:mizan2026@localhost:5432/mizan
   OPENAI_API_KEY=sk-your-real-key-here
   CORS_ALLOWED_ORIGINS=https://mizan.ye,https://app.mizan.ye
   EMAIL_HOST=smtp.sendgrid.net
   EMAIL_PORT=587
   EMAIL_HOST_USER=apikey
   EMAIL_HOST_PASSWORD=SG.your-sendgrid-key
   CELERY_BROKER_URL=redis://redis:6379/0
   REDIS_URL=redis://redis:6379/0
   ```

5. تعديل `settings.py`:
   ```python
   SECRET_KEY = env('SECRET_KEY')
   DEBUG = env.bool('DEBUG', default=False)
   ALLOWED_HOSTS = env.list('DJANGO_ALLOWED_HOSTS', default=['*'])
   ```

6. إضافة `.env` إلى `.gitignore` في جذر المشروع
7. إنشاء `.env.example` (بدون قيم حقيقية) للتوثيق
8. تحديث ملف `deploy_vps.sh` لينشئ `.env` تلقائيًا بالمفاتيح الصحيحة

### 1.2 تفعيل HTTPS وإعدادات SSL/TLS (يوم 1-2)

**الملفات المستهدفة:** `backend/mizan_backend/settings.py`, `nginx.conf`

1. تعديل `settings.py`:
   ```python
   if not DEBUG:
       SECURE_SSL_REDIRECT = True
       SECURE_PROXY_SSL_HEADER = ('HTTP_X_FORWARDED_PROTO', 'https')
       SESSION_COOKIE_SECURE = True
       CSRF_COOKIE_SECURE = True
       SECURE_HSTS_SECONDS = 31536000  # سنة واحدة
       SECURE_HSTS_INCLUDE_SUBDOMAINS = True
       SECURE_HSTS_PRELOAD = True
       SECURE_CONTENT_TYPE_NOSNIFF = True
       SECURE_BROWSER_XSS_FILTER = True
       SECURE_REFERRER_POLICY = 'strict-origin-when-cross-origin'
       X_FRAME_OPTIONS = 'DENY'
   ```

2. تحديث `nginx.conf`:
   ```nginx
   # إضافة SSL باستخدام Let's Encrypt
   ssl_certificate /etc/letsencrypt/live/mizan.ye/fullchain.pem;
   ssl_certificate_key /etc/letsencrypt/live/mizan.ye/privkey.pem;
   ssl_protocols TLSv1.2 TLSv1.3;
   ssl_ciphers HIGH:!aNULL:!MD5;
   ssl_prefer_server_ciphers on;
   ssl_session_cache shared:SSL:10m;
   ssl_session_timeout 1h;
   
   # HSTS
   add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
   ```

3. إضافة `certbot` إلى `docker-compose.yml`:
   ```yaml
   certbot:
     image: certbot/certbot
     volumes:
       - ./certbot/conf:/etc/letsencrypt
       - ./certbot/www:/var/www/certbot
     command: certonly --webroot --webroot-path=/var/www/certbot --email admin@mizan.ye --agree-tos --no-eff-email -d mizan.ye -d www.mizan.ye
   ```

### 1.3 تقوية JWT (يوم 2)

**الملف المستهدف:** `backend/mizan_backend/settings.py`

1. تعديل إعدادات SIMPLE_JWT:
   ```python
   SIMPLE_JWT = {
       'ACCESS_TOKEN_LIFETIME': timedelta(minutes=15),  # 15 دقيقة فقط (كان يوم كامل!)
       'REFRESH_TOKEN_LIFETIME': timedelta(days=30),
       'ROTATE_REFRESH_TOKENS': True,  # إبطال التوكن القديم عند التحديث
       'BLACKLIST_AFTER_ROTATION': True,  # إضافة التوكن القديم للقائمة السوداء
       'UPDATE_LAST_LOGIN': True,
       'ALGORITHM': 'HS256',
       'SIGNING_KEY': env('SECRET_KEY'),
       'AUTH_HEADER_TYPES': ('Bearer',),
       'AUTH_TOKEN_CLASSES': ('rest_framework_simplejwt.tokens.AccessToken',),
       'TOKEN_TYPE_CLAIM': 'token_type',
       'JTI_CLAIM': 'jti',
       'SLIDING_TOKEN_REFRESH_EXP_CLAIM': 'refresh_exp',
       # تفعيل التحقق من device fingerprint (مستقبلي)
   }
   ```

2. تفعيل `token_blacklist` في `INSTALLED_APPS` (موجود بالفعل)
3. تشغيل migration:
   ```bash
   python manage.py migrate
   ```

4. إضافة تسجيل الخروج مع إبطال التوكن (في `accounts/views.py`):
   ```python
   from rest_framework_simplejwt.tokens import RefreshToken
   
   class LogoutView(APIView):
       def post(self, request):
           try:
               refresh_token = request.data["refresh"]
               token = RefreshToken(refresh_token)
               token.blacklist()
               return Response(status=204)
           except Exception:
               return Response(status=400)
   ```

### 1.4 تفعيل التحقق الثنائي (2FA) (يوم 2-3)

**الملفات المستهدفة:** `accounts/twofa_views.py`, `accounts/serializers.py`

1. التحقق من أن `django-otp` و `qrcode` موجودان في `requirements.txt` (موجودان)
2. تفعيل OTPMiddleware في `settings.py` MIDDLEWARE (موجود)
3. إنشاء API endpoint لتوليد QR code للـ 2FA:
   ```python
   class Generate2FAQRView(APIView):
       def get(self, request):
           user = request.user
           device = user.totpdevice_set.first()
           if not device:
               device = TOTPDevice.objects.create(user=user, name="default")
           url = device.config_url
           img = qrcode.make(url)
           buffer = BytesIO()
           img.save(buffer, format="PNG")
           return Response({
               'qr_code': base64.b64encode(buffer.getvalue()).decode(),
               'secret': device.key,
               'url': url
           })
   ```
4. إضافة مسار 2FA في `accounts/urls.py`
5. إنشاء شاشة 2FA في Flutter (`lib/features/auth/presentation/screens/twofa_setup_screen.dart`)
6. إنشاء `TwoFAProvider` أو إضافة دالة 2FA إلى `AuthProvider`

### 1.5 تحصين ALLOWED_HOSTS و CSRF (يوم 3)

1. تغيير `ALLOWED_HOSTS` من `['*']` إلى نطاقات محددة:
   ```python
   ALLOWED_HOSTS = env.list('DJANGO_ALLOWED_HOSTS', default=[
       'mizan.ye',
       'www.mizan.ye',
       'api.mizan.ye',
       'almizanlawl.pythonanywhere.com',
       'localhost',
       '127.0.0.1',
   ])
   ```

2. تفعيل CSRF_COOKIE:
   ```python
   CSRF_COOKIE_SECURE = not DEBUG
   CSRF_COOKIE_HTTPONLY = True
   CSRF_TRUSTED_ORIGINS = env.list('CSRF_TRUSTED_ORIGINS', default=[
       'https://mizan.ye',
       'https://api.mizan.ye',
   ])
   ```

### 1.6 مراجعة صلاحيات الأدوار (Role Permissions) (يوم 3-4)

**الملفات المستهدفة:** جميع ملفات `views.py` في كل تطبيقات Django

1. لكل `ViewSet`، التحقق من أن `permission_classes` مضبوطة بشكل صحيح:
   ```python
   from rest_framework.permissions import IsAuthenticated
   from core.permissions import IsEngineer, IsLeadLawyer, IsTrainee, IsClient
   ```

2. إنشاء ملف `core/permissions.py`:
   ```python
   from rest_framework.permissions import BasePermission
   
   class IsEngineer(BasePermission):
       def has_permission(self, request, view):
           return request.user.role == 'engineer'
   
   class IsLeadLawyer(BasePermission):
       def has_permission(self, request, view):
           return request.user.role == 'lead_lawyer'
   
   class IsTrainee(BasePermission):
       def has_permission(self, request, view):
           return request.user.role == 'trainee'
   
   class IsClient(BasePermission):
       def has_permission(self, request, view):
           return request.user.role == 'client'
   
   class IsEngineerOrLeadLawyer(BasePermission):
       def has_permission(self, request, view):
           return request.user.role in ('engineer', 'lead_lawyer')
   ```

3. لكل ViewSet، إضافة:
   ```python
   class ClientViewSet(FirmScopedViewSet):
       permission_classes = [IsAuthenticated, IsLeadLawyer]
       # ...
   ```

4. مراجعة @action methods للتأكد من أنها تتحقق من الدور:
   ```python
   @action(detail=True, methods=['post'], permission_classes=[IsAuthenticated, IsEngineer])
   def activate_subscription(self, request, pk=None):
       # ...
   ```

### 1.7 إخفاء مسار admin الافتراضي (يوم 4)

**الملف المستهدف:** `mizan_backend/urls.py`

1. تغيير مسار admin من `/admin/` إلى مسار مخصص:
   ```python
   from django.contrib import admin
   from django.urls import path, include
   
   ADMIN_URL = env('ADMIN_URL', default='mizan-core-secure-portal/')
   
   urlpatterns = [
       path(ADMIN_URL, admin.site.urls),
       # ...
   ]
   ```

2. إضافة متغير `ADMIN_URL` إلى `.env`:
   ```env
   ADMIN_URL=mizan-core-secure-portal/
   ```

3. إضافة `PermissionAdmin` للتحكم بمن يرى admin:
   ```python
   # في accounts/admin.py
   class UserAdmin(admin.ModelAdmin):
       def has_module_permission(self, request):
           return request.user.is_superuser or request.user.role == 'engineer'
   ```

### 1.8 مراجعة Threat Model (نموذج التهديدات) (يوم 4-5)

إنشاء وثيقة `THREAT_MODEL.md` تغطي:
1. **سيناريوهات الهجوم المحتملة:**
   - سرقة JWT Token
   - هجمات SQL Injection
   - هجمات XSS عبر المستندات المرفوعة
   - هجمات CSRF
   - هجمات Host Header
   - تجاوز عزل المكاتب (Tenant Escape)
   - رفع ملفات ضارة
   - هجمات Brute Force على login
2. **الإجراءات الوقائية لكل سيناريو**
3. **خطة الاستجابة للاختراق**

### 1.9 مراجعة الـ Custom Actions في الـ ViewSets (يوم 5)

**الملف المستهدف:** جميع `views.py` في تطبيقات Django

1. جرد جميع `@action` methods في المشروع (بحث بـ):
   ```bash
   rg "@action" --type py backend/
   ```

2. لكل `@action`، التأكد من:
   - وجود `permission_classes` مناسبة
   - أن `get_queryset()` يُستخدم لعزل البيانات (وليس `self.model.objects.get(pk=...)`)
   - أن `serializer_class` محدد بشكل صريح

3. إصلاح أي `@action` يستخدم `self.model` مباشرة:
   ```python
   # خطأ ❌
   case = self.model.objects.get(pk=pk)
   
   # صحيح ✅
   case = self.get_queryset().get(pk=pk)
   ```

### 1.10 مراجعة الـ Serializers (يوم 5-6)

1. التأكد من أن الـ `create()` و `update()` في الـ Serializers لا تسمح بتمرير firm_id من خارج السياق:
   ```python
   class CaseSerializer(serializers.ModelSerializer):
       def create(self, validated_data):
           # حذف firm من validated_data إذا وصل
           validated_data.pop('firm', None)
           # تعيين firm من Context
           validated_data['firm'] = self.context['request'].user.firm
           return super().create(validated_data)
   ```

2. إضافة `Meta.fields = '__all__'` فقط إذا كان آمناً — الأفضل تحديد الحقول صراحةً

3. مراجعة `read_only_fields` — هل هناك حقول حساسة تُكتب؟

### 1.11 مراجعة رفع الملفات (File Upload Security) (يوم 6)

**الملف المستهدف:** `documents/views.py`, `documents/serializers.py`

1. التحقق من نوع الملف (MIME type validation):
   ```python
   import magic  # python-magic
   
   def validate_file(file):
       allowed_mimes = [
           'application/pdf',
           'image/jpeg', 'image/png', 'image/tiff',
           'application/msword',
           'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
       ]
       mime = magic.from_buffer(file.read(2048), mime=True)
       file.seek(0)
       if mime not in allowed_mimes:
           raise ValidationError(f'نوع الملف {mime} غير مسموح')
   ```

2. تحديد حد أقصى لحجم الملف (في `settings.py`):
   ```python
   MAX_UPLOAD_SIZE = 50 * 1024 * 1024  # 50 MB
   DATA_UPLOAD_MAX_MEMORY_SIZE = 50 * 1024 * 1024
   ```

3. التأكد من أن الملفات تُحذف من السيرفر عند حذف السجل (Django signals):
   ```python
   # في documents/signals.py
   @receiver(post_delete, sender=Document)
   def delete_file_on_delete(sender, instance, **kwargs):
       if instance.file:
           if os.path.isfile(instance.file.path):
               os.remove(instance.file.path)
   ```

### 1.12 مراجعة الـ Middleware (يوم 6-7)

1. `SubscriptionMiddleware` — هل تم اختباره مع جميع الحالات؟ (مستخدم جديد، اشتراك منتهي، تجربة مجانية)
2. `AuditMiddleware` — هل يسجل كل العمليات؟ هل هناك خطر تسجيل بيانات حساسة؟
3. `ForceArabicMiddleware` — هل يتعارض مع طلبات API؟ (يجب ألا يغير Accept-Language لطلبات API)
4. إضافة استثناءات للمسارات التي لا تحتاج Audit (مثل `/api/v1/auth/`):

## <a name="2"></a>المرحلة 2: البنية التحتية والنشر (Infrastructure & Deployment) — 10 أيام

### 2.1 شراء وتجهيز VPS (يوم 1-2)

**خيارات VPS الموصى بها (أولوية من Oracle Cloud المجاني):**
1. **Oracle Cloud Free Tier** (الأفضل): 2 AMD CPUs, 1 GB RAM, 100 GB HDD — مجانًا مدى الحياة
2. **Hetzner CX22**: 2 vCPUs, 4 GB RAM, 40 GB SSD — ~4 يورو/شهر
3. **DigitalOcean Basic**: 1 vCPU, 1 GB RAM, 25 GB SSD — ~6 دولار/شهر
4. **Abu Sana VPS** (محلي يمني): أفضل زمن استجابة داخل اليمن

**خطوات التجهيز:**
```bash
# 1. الاتصال بالخادم
ssh root@<vps-ip>

# 2. تحديث النظام
apt update && apt upgrade -y

# 3. تثبيت Docker و Docker Compose
apt install docker.io docker-compose -y

# 4. تثبيت Git
apt install git -y

# 5. إنشاء مستخدم للنظام
useradd -m -s /bin/bash mizan
usermod -aG docker mizan

# 6. نسخ مفتاح SSH
mkdir -p /home/mizan/.ssh
echo "your-public-key-here" >> /home/mizan/.ssh/authorized_keys
chown -R mizan:mizan /home/mizan/.ssh
```

### 2.2 إعداد PostgreSQL في الإنتاج (يوم 2-3)

**الملف المستهدف:** `backend/mizan_backend/settings.py`

1. تفعيل PostgreSQL:
   ```python
   # إزالة التعليق عن PostgreSQL
   DATABASES = {
       'default': {
           'ENGINE': 'django.db.backends.postgresql',
           'NAME': env('DB_NAME', default='mizan'),
           'USER': env('DB_USER', default='mizan'),
           'PASSWORD': env('DB_PASSWORD', default=''),
           'HOST': env('DB_HOST', default='localhost'),
           'PORT': env('DB_PORT', default='5432'),
           'OPTIONS': {
               'pool': {
                   'min_size': 2,
                   'max_size': 10,
                   'timeout': 30,
               }
           }
       }
   }
   ```

2. تثبيت `psycopg2-binary` في `requirements.txt` (موجود بالفعل)

3. ترحيل البيانات من SQLite إلى PostgreSQL:
   ```bash
   # 1. عمل نسخة احتياطية من SQLite
   python manage.py dumpdata --exclude auth.permission --exclude contenttypes > data.json
   
   # 2. تغيير الإعدادات إلى PostgreSQL
   # 3. تشغيل الترحيلات
   python manage.py migrate
   
   # 4. استيراد البيانات
   python manage.py loaddata data.json
   
   # 5. إعادة تعيين التسلسل
   python manage.py sqlsequencereset accounts firms clients cases | python manage.py dbshell
   ```

### 2.3 إعداد Docker Compose للإنتاج (يوم 3-4)

**الملف المستهدف:** `docker-compose.yml`

1. إضافة `restart: always` لجميع الخدمات
2. إضافة `depends_on` مع `condition: service_healthy` لـ PostgreSQL
3. إضافة `healthcheck` لـ Redis:
   ```yaml
   redis:
     healthcheck:
       test: ["CMD", "redis-cli", "ping"]
       interval: 10s
       timeout: 5s
       retries: 5
   ```
4. إضافة متغيرات البيئة لـ Celery Worker:
   ```yaml
   celery:
     environment:
       - C_FORCE_ROOT=true
       - DJANGO_SETTINGS_MODULE=mizan_backend.settings
   ```
5. إضافة `volumes` للبيانات الثابتة:
   ```yaml
   volumes:
     postgres_data:
     static_volume:
     media_volume:
     certbot_conf:
     certbot_www:
   ```

### 2.4 إعداد Nginx مع SSL (يوم 4-5)

**الملف المستهدف:** `nginx.conf`

1. إعداد Nginx كـ reverse proxy كامل:
   ```nginx
   upstream django {
       server backend:8000;
   }
   
   # HTTP -> HTTPS Redirect
   server {
       listen 80;
       server_name mizan.ye www.mizan.ye api.mizan.ye;
       return 301 https://$host$request_uri;
   }
   
   # HTTPS Server
   server {
       listen 443 ssl http2;
       server_name mizan.ye www.mizan.ye;
       
       # SSL Configuration
       ssl_certificate /etc/letsencrypt/live/mizan.ye/fullchain.pem;
       ssl_certificate_key /etc/letsencrypt/live/mizan.ye/privkey.pem;
       ssl_protocols TLSv1.2 TLSv1.3;
       ssl_ciphers HIGH:!aNULL:!MD5;
       
       # Security Headers
       add_header X-Frame-Options "DENY" always;
       add_header X-Content-Type-Options "nosniff" always;
       add_header X-XSS-Protection "1; mode=block" always;
       add_header Referrer-Policy "strict-origin-when-cross-origin" always;
       add_header Content-Security-Policy "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; font-src 'self' data:; connect-src 'self' ws://mizan.ye" always;
       
       # Static files
       location /static/ {
           alias /static/;
           expires 30d;
           add_header Cache-Control "public, immutable";
       }
       
       # Media files
       location /media/ {
           alias /media/;
           expires 7d;
       }
       
       # API & WebSocket
       location / {
           proxy_pass http://django;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection "upgrade";
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
           proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
           proxy_set_header X-Forwarded-Proto $scheme;
           proxy_read_timeout 86400;  # WebSocket needs long timeout
       }
   }
   ```

2. إضافة سكربت لتجديد SSL تلقائيًا (Cron job عبر Celery Beat أو systemd timer)

### 2.5 إعداد CI/CD Pipeline (يوم 5-7)

**الملف المستهدف:** `.github/workflows/deploy.yml`

1. توسيع pipeline الحالي (موجود ولكن ناقص):
   ```yaml
   name: Full CI/CD Pipeline
   
   on:
     push:
       branches: [ main, develop ]
     pull_request:
       branches: [ main ]
     release:
       types: [ published ]
   
   jobs:
     # 1. اختبارات Django
     django-test:
       runs-on: ubuntu-latest
       services:
         postgres:
           image: postgres:16-alpine
           env:
             POSTGRES_DB: mizan_test
             POSTGRES_USER: mizan
             POSTGRES_PASSWORD: mizan2026
           ports:
             - 5432:5432
         redis:
           image: redis:7-alpine
           ports:
             - 6379:6379
       steps:
         - uses: actions/checkout@v4
         - uses: actions/setup-python@v5
           with:
             python-version: '3.10'
         - name: Install dependencies
           run: |
             cd backend
             pip install -r requirements.txt
         - name: Run Django tests
           run: |
             cd backend
             python manage.py test --verbosity=2
           env:
             DATABASE_URL: postgres://mizan:mizan2026@localhost:5432/mizan_test
             DJANGO_SETTINGS_MODULE: mizan_backend.settings
             SECRET_KEY: test-key-not-for-production
             DEBUG: 'False'
   
     # 2. تحليل Flutter (lint + analyze)
     flutter-analyze:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v4
         - uses: subosito/flutter-action@v2
           with:
             flutter-version: '3.22'
         - name: Get packages
           run: |
             cd yemen_legal_platform
             flutter pub get
         - name: Run analyzer
           run: |
             cd yemen_legal_platform
             flutter analyze --no-fatal-infos
   
     # 3. بناء Windows
     build-windows:
       needs: [django-test, flutter-analyze]
       if: github.ref == 'refs/heads/main'
       runs-on: windows-latest
       steps:
         - uses: actions/checkout@v4
         - uses: subosito/flutter-action@v2
           with:
             flutter-version: '3.22'
         - name: Build Windows
           run: |
             cd yemen_legal_platform
             flutter build windows --release
         - name: Create Installer
           run: |
             # استخدام iscc من Inno Setup لتوليد المثبت
             "C:\Program Files (x86)\Inno Setup 6\iscc.exe" installer.iss
         - name: Upload Artifact
           uses: actions/upload-artifact@v4
           with:
             name: mizan-windows-installer
             path: installer_output/
   
     # 4. بناء Android APK
     build-android:
       needs: [django-test, flutter-analyze]
       if: github.ref == 'refs/heads/main'
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v4
         - uses: subosito/flutter-action@v2
           with:
             flutter-version: '3.22'
         - name: Setup Java
           uses: actions/setup-java@v4
           with:
             distribution: 'zulu'
             java-version: '17'
         - name: Decode Keystore
           run: |
             echo "${{ secrets.KEYSTORE_BASE64 }}" | base64 --decode > android/app/mizan-keystore.jks
         - name: Create key.properties
           run: |
             echo "storePassword=${{ secrets.KEYSTORE_PASSWORD }}" > android/key.properties
             echo "keyPassword=${{ secrets.KEY_PASSWORD }}" >> android/key.properties
             echo "keyAlias=${{ secrets.KEY_ALIAS }}" >> android/key.properties
             echo "storeFile=mizan-keystore.jks" >> android/key.properties
         - name: Build APK
           run: |
             cd yemen_legal_platform
             flutter build apk --release --split-per-abi
         - name: Upload APK
           uses: actions/upload-artifact@v4
           with:
             name: mizan-android-apk
             path: yemen_legal_platform/build/app/outputs/flutter-apk/*.apk
   
     # 5. نشر إلى VPS
     deploy:
       needs: [django-test, flutter-analyze]
       if: github.ref == 'refs/heads/main'
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v4
         - name: Deploy to VPS
           uses: appleboy/ssh-action@v1.0.3
           with:
             host: ${{ secrets.VPS_HOST }}
             username: ${{ secrets.VPS_USER }}
             key: ${{ secrets.VPS_SSH_KEY }}
             script: |
               cd /opt/mizan
               git pull origin main
               docker compose down
               docker compose build --no-cache backend
               docker compose up -d
               docker compose exec -T backend python manage.py migrate --noinput
               docker compose exec -T backend python manage.py collectstatic --noinput
               echo "✅ Deployment complete at $(date)"
   ```

### 2.6 إعداد Celery في الإنتاج (يوم 7)

**الملف المستهدف:** `backend/mizan_backend/settings.py`

1. التأكد من إعدادات Celery صحيحة:
   ```python
   CELERY_BROKER_URL = env('CELERY_BROKER_URL', default='redis://localhost:6379/0')
   CELERY_RESULT_BACKEND = 'django-db'
   CELERY_ACCEPT_CONTENT = ['json']
   CELERY_TASK_SERIALIZER = 'json'
   CELERY_RESULT_SERIALIZER = 'json'
   CELERY_TIMEZONE = 'Asia/Aden'
   CELERY_TASK_TRACK_STARTED = True
   CELERY_TASK_TIME_LIMIT = 30 * 60  # 30 دقيقة حد أقصى لكل مهمة
   CELERY_WORKER_MAX_TASKS_PER_CHILD = 200  # إعادة تشغيل العامل بعد 200 مهمة (لمنع تسرب الذاكرة)
   ```

2. مراجعة مهام Celery Beat:
   ```python
   CELERY_BEAT_SCHEDULE = {
       'auto-backup-daily': {
           'task': 'backup.tasks.create_auto_backup',
           'schedule': crontab(hour=2, minute=0),  # 2 AM كل يوم
       },
       'cleanup-logs-weekly': {
           'task': 'backup.tasks.cleanup_old_logs',
           'schedule': crontab(hour=3, minute=0, day_of_week=0),  # 3 AM كل أحد
       },
       'send-reminders-daily': {
           'task': 'backup.tasks.send_reminders',
           'schedule': crontab(hour=8, minute=0),  # 8 AM كل يوم
       },
       'cleanup-expired-subscriptions': {
           'task': 'billing.tasks.cleanup_expired_subscriptions',
           'schedule': crontab(hour=0, minute=30),  # 12:30 AM كل يوم
       },
       'send-subscription-expiry-warnings': {
           'task': 'billing.tasks.send_expiry_warnings',
           'schedule': crontab(hour=9, minute=0),  # 9 AM كل يوم
       },
   }
   ```

### 2.7 إعداد النسخ الاحتياطي الخارجي (يوم 7-8)

**الملف المستهدف:** `backend/backup/tasks.py`

1. تعديل مهمة `create_auto_backup` لرفع النسخة إلى S3:
   ```python
   import boto3
   from django.conf import settings
   
   def upload_to_s3(file_path, bucket_name='mizan-backups'):
       s3 = boto3.client(
           's3',
           aws_access_key_id=settings.AWS_ACCESS_KEY_ID,
           aws_secret_access_key=settings.AWS_SECRET_ACCESS_KEY,
           endpoint_url=settings.S3_ENDPOINT_URL,  # Backblaze B2 أو Wasabi
       )
       key = f"backups/{datetime.now().strftime('%Y/%m/%d/%H%M%S')}_{os.path.basename(file_path)}"
       s3.upload_file(file_path, bucket_name, key)
       return key
   ```

2. إضافة `boto3` إلى `requirements.txt`
3. إضافة متغيرات S3 إلى `.env`:
   ```env
   AWS_ACCESS_KEY_ID=your-access-key
   AWS_SECRET_ACCESS_KEY=your-secret-key
   S3_ENDPOINT_URL=https://s3.us-west-004.backblazeb2.com
   S3_BUCKET_NAME=mizan-backups
   ```

4. إضافة وظيفة للتنظيف: حذف النسخ الأقدم من 90 يومًا من S3
5. إضافة وظيفة لاختبار سلامة النسخة (اختبار استعادة أسبوعي)

### 2.8 مراقبة النظام (Monitoring) (يوم 8)

1. إضافة Sentry لتتبع الأخطاء (مجاني):
   ```bash
   pip install sentry-sdk
   ```
   ```python
   # في settings.py
   import sentry_sdk
   from sentry_sdk.integrations.django import DjangoIntegration
   
   sentry_sdk.init(
       dsn=env('SENTRY_DSN', default=''),
       integrations=[DjangoIntegration()],
       traces_sample_rate=0.1,  # 10% من الطلبات للـ tracing
       send_default_pii=False,
   )
   ```

2. إضافة مراقبة لـ PostgreSQL:
   ```yaml
   # إضافة pg_stat_statements في PostgreSQL
   # أو استخدام pgBadger لتقارير الأداء
   ```

3. إضافة مراقبة لـ Redis:
   ```bash
   # استخدام redis-cli INFO stats
   redis-cli INFO stats | grep -E "total_connections_received|total_commands_processed"
   ```

4. إضافة أداة مراقبة Uptime (مثل UptimeRobot — مجاني لـ 50 فحصًا)

### 2.9 تكبير حجم الذاكرة الافتراضية (يوم 8-9)

**للحل المحلي (بناء APK):**
```powershell
# تشغيل كـ Administrator
wmic computersystem where name="%computername%" set AutomaticManagedPagefile=False
# تعيين Pagefile يدويًا
wmic pagefileset where name="C:\\pagefile.sys" set InitialSize=8192,MaximumSize=16384
# أو عبر PowerShell
Set-ComputerInfo -PageFile @{
    Drive = "C:"
    InitialSize = 8192
    MaximumSize = 16384
}
```

**لخادم VPS:**
```bash
# إضافة Swap (إذا كانت RAM أقل من 2GB)
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' | tee -a /etc/fstab
```

### 2.10 تحسين أداء Django (يوم 9-10)

1. إضافة `django-cache` مع Redis:
   ```python
   CACHES = {
       'default': {
           'BACKEND': 'django_redis.cache.RedisCache',
           'LOCATION': env('REDIS_URL', default='redis://localhost:6379/0'),
           'OPTIONS': {
               'CLIENT_CLASS': 'django_redis.client.DefaultClient',
               'SERIALIZER': 'django_redis.serializers.json.JSONSerializer',
           },
           'KEY_PREFIX': 'mizan',
           'TIMEOUT': 300,  # 5 دقائق
       }
   }
   ```

2. تخزين نتائج استعلامات القوانين (التي لا تتغير) في الكاش:
   ```python
   from django.core.cache import cache
   
   class LawViewSet(viewsets.ReadOnlyModelViewSet):
       def list(self, request):
           cache_key = f'law_list_{request.user.firm_id}'
           result = cache.get(cache_key)
           if not result:
               result = super().list(request).data
               cache.set(cache_key, result, 3600 * 24)  # 24 ساعة
           return Response(result)
   ```

3. إضافة `select_related` و `prefetch_related` لتقليل استعلامات N+1:
   ```python
   class CaseViewSet(FirmScopedViewSet):
       def get_queryset(self):
           return super().get_queryset().select_related(
               'client', 'assigned_to', 'created_by'
           ).prefetch_related(
               'session_set', 'document_set', 'task_set'
           )
   ```

4. إضافة فهارس قاعدة البيانات للحقول المستخدمة بكثرة في البحث:
   - `Case.firm_id + Case.created_at`
   - `Client.firm_id + Client.name`
   - `Session.case_id + Session.date`
   - `Task.assigned_to_id + Task.status`

---

## <a name="3"></a>المرحلة 3: تكييف النظام للسوق اليمني (Yemen Market Fit) — 8 أيام

### 3.1 حل مشكلة CanvasKit (White Screen) (يوم 1)

**الملف المستهدف:** `yemen_legal_platform/web/`

1. تعديل `index.html` لتحميل الخطوط محليًا:
   ```html
   <!-- إزالة تحميل Google Fonts عبر CDN -->
   <!-- <link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;600;700&display=swap" rel="stylesheet"> -->
   
   <!-- استخدام الخطوط المحلية -->
   <style>
       @font-face {
           font-family: 'Cairo';
           src: url('fonts/Cairo-Regular.ttf') format('truetype');
           font-weight: 400;
           font-style: normal;
       }
       @font-face {
           font-family: 'Cairo';
           src: url('fonts/Cairo-Bold.ttf') format('truetype');
           font-weight: 700;
           font-style: normal;
       }
   </style>
   ```

2. إنشاء مجلد `web/fonts/` ونسخ ملفات الخطوط فيه
3. تعديل `flutter build` command:
   ```bash
   flutter build web --web-renderer html --release
   ```
   لا `--csp` (لأننا نستخدم `'unsafe-inline'` للأنماط)
4. اختبار على متصفح داخل اليمن (أو استخدام VPN يمني للاختبار)

### 3.2 دعم العمل دون اتصال (Offline-First) — المرحلة الأولى (يوم 2-4)

**الملفات المستهدفة:**
- `yemen_legal_platform/pubspec.yaml`
- `yemen_legal_platform/lib/core/storage/`
- جميع Providers

#### خطوات التنفيذ:

1. إضافة dependencies:
   ```yaml
   dependencies:
     hive: ^2.2.3
     hive_flutter: ^1.1.0
     connectivity_plus: ^5.0.2
     path_provider: ^2.1.0
   ```

2. إنشاء `lib/core/storage/local_database.dart`:
   ```dart
   import 'package:hive/hive.dart';
   import 'package:hive_flutter/hive_flutter.dart';
   
   class LocalDatabase {
     static Future<void> init() async {
       await Hive.initFlutter();
       // تسجيل TypeAdapters للموديلات
       Hive.registerAdapter(CaseModelAdapter());
       Hive.registerAdapter(ClientModelAdapter());
       Hive.registerAdapter(TaskModelAdapter());
       Hive.registerAdapter(SessionModelAdapter());
     }
     
     static Box<T> getBox<T>(String name) => Hive.box<T>(name);
   }
   ```

3. إنشاء نموذج متوافق مع Hive لكل موديل:
   ```dart
   @HiveType(typeId: 0)
   class CaseModel extends HiveObject {
     @HiveField(0)
     final int id;
     @HiveField(1)
     final String title;
     @HiveField(2)
     final String? status;
     @HiveField(3)
     final String? stage;
     @HiveField(4)
     final DateTime? createdAt;
     @HiveField(5)
     final String? caseNumber;
     @HiveField(6)
     final String? court;
     @HiveField(7)
     bool isSynced;  // هل تمت مزامنته مع السيرفر
     
     // تحويل من JSON API إلى Hive model
     factory CaseModel.fromJson(Map<String, dynamic> json) {
       return CaseModel(
         id: json['id'],
         title: json['title'],
         status: json['status'],
         stage: json['stage'],
         createdAt: DateTime.parse(json['created_at']),
         caseNumber: json['case_number'],
         court: json['court'],
         isSynced: true,
       );
     }
   }
   ```

4. تشغيل `flutter pub run build_runner build` لتوليد ملفات TypeAdapter

5. إنشاء `SyncService` في `lib/core/services/sync_service.dart`:
   ```dart
   class SyncService {
     final Connectivity _connectivity = Connectivity();
     final LocalDatabase _localDb = LocalDatabase();
     final HttpClient _httpClient = HttpClient();
     
     StreamSubscription? _connectivitySubscription;
     
     // قائمة الانتظار للعمليات غير المتزامنة
     final List<SyncOperation> _pendingOps = [];
     
     Future<void> startMonitoring() async {
       _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
         List<ConnectivityResult> results,
       ) async {
         if (results.contains(ConnectivityResult.wifi) ||
             results.contains(ConnectivityResult.mobile)) {
           await _syncPending();
         }
       });
     }
     
     Future<void> _syncPending() async {
       for (final op in _pendingOps) {
         try {
           await op.execute(_httpClient);
           _pendingOps.remove(op);
         } catch (e) {
           print('Sync failed for ${op.id}: $e');
         }
       }
     }
     
     Future<void> saveOffline(String boxName, dynamic data) async {
       final box = Hive.box(boxName);
       await box.add(data);
       _pendingOps.add(SyncOperation(
         id: DateTime.now().millisecondsSinceEpoch.toString(),
         action: 'create',
         boxName: boxName,
         data: data,
       ));
     }
   }
   ```

6. تعديل كل Provider ليدعم الـ Offline mode:
   ```dart
   // مثال: CasesProvider
   class CasesProvider extends ChangeNotifier {
     final _localDb = LocalDatabase();
     final _httpClient = HttpClient();
     final _syncService = SyncService();
     
     Future<void> loadCases() async {
       // 1. عرض البيانات المحلية فورًا
       final localCases = _localDb.getBox<CaseModel>('cases').values.toList();
       _cases = localCases;
       notifyListeners();
       
       // 2. جلب البيانات من السيرفر في الخلفية
       try {
         final response = await _httpClient.get('/api/v1/cases/');
         final serverCases = (response.data as List).map((j) => 
           CaseModel.fromJson(j)
         ).toList();
         
         // 3. تحديث البيانات المحلية
         final box = _localDb.getBox<CaseModel>('cases');
         await box.clear();
         await box.addAll(serverCases);
         
         _cases = serverCases;
         notifyListeners();
       } catch (e) {
         // استمر في عرض البيانات المحلية — لا يهم فشل الاتصال
       }
     }
   }
   ```

7. إضافة indicator مرئي للمستخدم لحالة المزامنة:
   ```dart
   // Widget صغير يظهر في AppBar
   class SyncStatusIndicator extends StatelessWidget {
     @override
     Widget build(BuildContext context) {
       return Consumer<SyncService>(
         builder: (context, sync, _) {
           if (sync.isSyncing) {
             return SizedBox(
               width: 16,
               height: 16,
               child: CircularProgressIndicator(strokeWidth: 2),
             );
           }
           if (sync.hasPendingOps) {
             return Badge(
               label: Text('${sync.pendingCount}'),
               child: Icon(Icons.sync_problem, color: Colors.orange),
             );
           }
           return Icon(Icons.cloud_done, color: Colors.green, size: 18);
         },
       );
     }
   }
   ```

### 3.3 تحسين نظام الدفع اليمني (يوم 4-6)

**الملفات المستهدفة:**
- `backend/billing/views.py`
- `backend/billing/yemeni_payment.py`
- `yemen_legal_platform/lib/features/engineer/presentation/screens/subscriptions_screen.dart`

1. إنشاء لوحة تأكيد الدفع في واجهة المهندس:
   - عرض طلبات الدفع المعلقة (Pending) في بطاقات منفصلة
   - زر "تأكيد الدفع" — يغير حالة PaymentCode إلى `confirmed`
   - زر "إنشاء رمز دفع جديد" للمكاتب
   - إشعار فوري للمحامي عند تأكيد الدفع

2. إنشاء رسالة WhatsApp تلقائية لتأكيد الدفع:
   ```dart
   // في whatsapp_utils.dart
   static String generatePaymentConfirmationMessage({
     required String firmName,
     required String planName,
     required String amount,
     required String paymentCode,
   }) {
     return '''
   ⚖️ الميزان القانوني
   
   تم تأكيد اشتراك مكتب $firmName
   📋 الباقة: $planName
   💰 المبلغ: $amount يمني
   🔑 رمز الدفع: $paymentCode
   
   شكرًا لثقتكم 🙏
   ''';
   }
   ```

3. إضافة حقل `payment_qr_code` إلى نموذج `PaymentCode` (للمستقبل عند توفر API يمني)

### 3.4 تحسين دعم الخطوط العربية (يوم 6-7)

1. تنزيل خطوط Google Fonts محليًا:
   - [Cairo](https://fonts.google.com/specimen/Cairo) — للعناوين
   - [Noto Kufi Arabic](https://fonts.google.com/noto/specimen/Noto+Kufi+Arabic) — للنصوص
   - [Amiri](https://fonts.google.com/specimen/Amiri) — للنصوص القانونية (خط يشبه الخطوط القانونية التقليدية)

2. إضافة الخطوط إلى `pubspec.yaml`:
   ```yaml
   fonts:
     - family: Cairo
       fonts:
         - asset: assets/fonts/Cairo-Regular.ttf
         - asset: assets/fonts/Cairo-Bold.ttf
           weight: 700
         - asset: assets/fonts/Cairo-SemiBold.ttf
           weight: 600
     - family: Amiri
       fonts:
         - asset: assets/fonts/Amiri-Regular.ttf
         - asset: assets/fonts/Amiri-Bold.ttf
           weight: 700
   ```

3. إزالة الاعتماد على `google_fonts` package (لأنه يحاول تحميل الخطوط من الإنترنت)
4. تعديل `AppTheme` لاستخدام الخطوط المحلية:
   ```dart
   static const TextTheme arabicTextTheme = TextTheme(
     displayLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
     bodyLarge: TextStyle(fontFamily: 'Cairo'),
     bodyMedium: TextStyle(fontFamily: 'Cairo'),
     // ... إلخ
   );
   ```

### 3.5 تحسين زمن تحميل التطبيق (يوم 7)

1. تفعيل التحميل البطيء (Lazy Loading) للشاشات:
   ```dart
   // في app_router.dart
   final routes = [
     GoRoute(
       path: '/cases',
       builder: (context, state) => const CasesListScreen(),
     ),
     // ... باقي المسارات
   ];
   ```
   (GoRouter يدعم التحميل البطيء افتراضيًا)

2. تصغير الصور المرفوعة:
   إضافة `flutter_image_compress` إلى `pubspec.yaml`:
   ```yaml
   flutter_image_compress: ^2.1.0
   ```
   تعديل `HttpClient.uploadFile` لضغط الصور قبل الرفع:
   ```dart
   Future<http.StreamedResponse> uploadFile({
     required String url,
     required File file,
     bool compress = true,
   }) async {
     File uploadFile = file;
     if (compress && _isImage(file.path)) {
       final compressed = await FlutterImageCompress.compressAndGetFile(
         file.path,
         '${file.path}_compressed.jpg',
         quality: 70,
         minWidth: 1920,
         minHeight: 1080,
       );
       if (compressed != null) {
         uploadFile = compressed;
       }
     }
     // ... باقي الكود
   }
   
   bool _isImage(String path) {
     final ext = path.split('.').last.toLowerCase();
     return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
   }
   ```

3. تخزين مؤقت للصور (Image Cache):
   ```yaml
   cached_network_image: ^3.3.0  # موجود بالفعل
   ```

### 3.6 معالجة الـ PDFs غير المقروءة (يوم 7-8)

1. استخدام Google Cloud Vision API لـ OCR على الـ PDFs الممسوحة ضوئيًا:
   ```python
   # backend/laws/management/commands/ocr_pdf.py
   import pytesseract
   from pdf2image import convert_from_path
   
   class Command(BaseCommand):
       def handle(self, *args, **options):
           pdf_path = options['pdf']
           images = convert_from_path(pdf_path, dpi=300)
           for i, image in enumerate(images):
               text = pytesseract.image_to_string(image, lang='ara')
               # حفظ النص في قاعدة البيانات
   ```

2. إضافة `pytesseract` و `pdf2image` و `Pillow` إلى `requirements.txt`:
   ```txt
   pytesseract>=0.3.10
   pdf2image>=1.16.3
   Pillow>=10.0.0  # موجود بالفعل
   ```

3. تثبيت Tesseract OCR (مع دعم اللغة العربية):
   ```bash
   # Ubuntu/Debian
   apt install tesseract-ocr tesseract-ocr-ara
   
   # Windows
   # تحميل من https://github.com/UB-Mannheim/tesseract/wiki
   ```

---

## <a name="4"></a>المرحلة 4: إكمال الميزات الناقصة (Feature Completion) — 5 أيام

### 4.1 تحديثات القضايا للمتدربين (CaseUpdate) (يوم 1-2)

**الملفات الجديدة:**
- `backend/cases/models.py` — إضافة `CaseUpdate` model
- `backend/cases/serializers.py` — إضافة `CaseUpdateSerializer`
- `backend/cases/views.py` — إضافة `CaseUpdateViewSet`
- Flutter trainee screens

1. نموذج CaseUpdate في Django:
   ```python
   class CaseUpdate(models.Model):
       case = models.ForeignKey(Case, on_delete=models.CASCADE, related_name='updates')
       created_by = models.ForeignKey(User, on_delete=models.CASCADE)
       update_type = models.CharField(max_length=20, choices=[
           ('hearing', 'جلسة'),
           ('filing', 'مذكرة/مستند'),
           ('note', 'ملاحظة'),
           ('status_change', 'تغيير حالة'),
           ('task_completed', 'إنجاز مهمة'),
       ])
       content = models.TextField()
       attachment = models.FileField(upload_to='case_updates/', null=True, blank=True)
       is_visible_to_client = models.BooleanField(default=True)
       created_at = models.DateTimeField(auto_now_add=True)
       
       class Meta:
           ordering = ['-created_at']
           verbose_name = 'تحديث قضية'
           verbose_name_plural = 'تحديثات القضايا'
   ```

2. تشغيل `makemigrations` و `migrate`

3. إضافة Serializer و ViewSet:
   ```python
   class CaseUpdateSerializer(serializers.ModelSerializer):
       created_by_name = serializers.CharField(source='created_by.get_full_name', read_only=True)
       
       class Meta:
           model = CaseUpdate
           fields = '__all__'
           read_only_fields = ['created_by', 'created_at']
   
   class CaseUpdateViewSet(ModelViewSet):
       serializer_class = CaseUpdateSerializer
       
       def get_queryset(self):
           case_id = self.kwargs.get('case_pk')
           return CaseUpdate.objects.filter(case_id=case_id)
       
       def perform_create(self, serializer):
           case = get_object_or_404(Case, pk=self.kwargs['case_pk'])
           serializer.save(created_by=self.request.user, case=case)
   ```

4. إضافة routing في `cases/urls.py`:
   ```python
   router.register(r'cases/<int:case_pk>/updates', CaseUpdateViewSet, basename='case-updates')
   ```

5. شاشة تحديثات القضية في Flutter (للمتدرب):
   إنشاء `lib/features/trainee/presentation/screens/case_update_screen.dart`:
   ```dart
   class CaseUpdateScreen extends StatefulWidget {
     final int caseId;
     const CaseUpdateScreen({required this.caseId});
     // ...
   }
   ```
   
6. شاشة عرض التحديثات (خط زمني) في `trainee_case_detail_screen.dart`:
   ```dart
   // إضافة تبويب "التحديثات" في تفاصيل القضية للمتدرب
   TimelineView(
     updates: caseUpdates,
     onAdd: () => Navigator.push(
       context,
       MaterialPageRoute(builder: (_) => CaseUpdateScreen(caseId: case.id)),
     ),
   )
   ```

### 4.2 عرض القضايا للموكلين (يوم 2-3)

1. إضافة نقطة API لعرض قضايا الموكل:
   ```python
   # في cases/views.py
   class ClientCasesViewSet(viewsets.ReadOnlyModelViewSet):
       serializer_class = ClientCaseSerializer
       permission_classes = [IsAuthenticated, IsClient]
       
       def get_queryset(self):
           user = self.request.user
           return Case.objects.filter(client__email=user.email)
   ```

2. إضافة serializer يعرض تحديثات القضية:
   ```python
   class ClientCaseSerializer(serializers.ModelSerializer):
       updates = CaseUpdateSerializer(
           many=True,
           read_only=True,
           source='caseupdate_set.filter(is_visible_to_client=True)'
       )
       next_hearing = serializers.SerializerMethodField()
       
       def get_next_hearing(self, obj):
           next_session = obj.session_set.filter(
               date__gte=datetime.now()
           ).order_by('date').first()
           if next_session:
               return {
                   'date': next_session.date,
                   'location': next_session.location,
                   'notes': next_session.notes,
               }
           return None
       
       class Meta:
           model = Case
           fields = ['id', 'title', 'case_number', 'status', 'stage',
                     'updates', 'next_hearing', 'created_at']
   ```

3. تحسين شاشة `client_my_case_screen.dart`:
   ```dart
   class ClientMyCaseScreen extends StatelessWidget {
     @override
     Widget build(BuildContext context) {
       return Consumer<CasesProvider>(
         builder: (context, casesProvider, _) {
           final cases = casesProvider.clientCases;
           return ListView.builder(
             itemCount: cases.length,
             itemBuilder: (context, index) {
               final c = cases[index];
               return Card(
                 child: ExpansionTile(
                   title: Text(c.title),
                   subtitle: Text('الحالة: ${c.status}'),
                   children: [
                     // عرض التحديثات في خط زمني
                     _TimelineWidget(updates: c.updates),
                   ],
                 ),
               );
             },
           );
         },
       );
     }
   }
   ```

### 4.3 تحسين لوحة المتدرب (يوم 3-4)

1. إضافة إحصائيات المتدرب في `trainee_dashboard_screen.dart`:
   ```dart
   // عدد القضايا الموكلة
   // عدد المهام المكتملة
   // عدد التحديثات اليوم
   // آخر 5 تحديثات
   ```

2. إضافة زر "تحديث جديد" سريع في الـ Dashboard

### 4.4 تصدير PDF (يوم 4-5)

1. إنشاء endpoint لتوليد تقارير PDF:
   ```python
   # في exports/views.py
   class InvoicePDFView(APIView):
       def get(self, request, invoice_id):
           invoice = get_object_or_404(Invoice, pk=invoice_id, firm=request.user.firm)
           
           html = render_to_string('invoice_pdf.html', {
               'invoice': invoice,
               'firm': request.user.firm,
               'client': invoice.client,
               'items': invoice.items.all(),
           })
           
           pdf = WeasyPrint(html).write_pdf()
           
           response = HttpResponse(pdf, content_type='application/pdf')
           response['Content-Disposition'] = f'attachment; filename="فاتورة_{invoice.number}.pdf"'
           return response
   ```

2. إنشاء قالب HTML للفاتورة: `billing/templates/invoice_pdf.html`:
   ```html
   <!DOCTYPE html>
   <html dir="rtl">
   <head>
       <meta charset="utf-8">
       <style>
           body { font-family: 'DejaVu Sans', sans-serif; padding: 40px; }
           .header { text-align: center; border-bottom: 2px solid #D4AF37; padding-bottom: 20px; }
           .gold { color: #D4AF37; }
           table { width: 100%; border-collapse: collapse; margin: 20px 0; }
           th, td { border: 1px solid #ddd; padding: 12px; text-align: right; }
           th { background: #1A2A4A; color: #D4AF37; }
           .total { font-size: 18px; font-weight: bold; color: #D4AF37; text-align: left; }
       </style>
   </head>
   <body>
       <div class="header">
           <h1 class="gold">⚖️ الميزان القانوني</h1>
           <h2>فاتورة {{ invoice.number }}</h2>
       </div>
       <p><strong>التاريخ:</strong> {{ invoice.created_at|date:"Y-m-d" }}</p>
       <p><strong>الموكل:</strong> {{ client.name }}</p>
       <table>
           <tr><th>البيان</th><th>الكمية</th><th>السعر</th><th>الإجمالي</th></tr>
           {% for item in items %}
           <tr>
               <td>{{ item.description }}</td>
               <td>{{ item.quantity }}</td>
               <td>{{ item.unit_price }}</td>
               <td>{{ item.total }}</td>
           </tr>
           {% endfor %}
       </table>
       <div class="total">
           الإجمالي: {{ invoice.amount_yer }} يمني
       </div>
   </body>
   </html>
   ```

3. إضافة زر "تصدير PDF" في شاشة `invoice_detail_screen.dart`:
   ```dart
   ElevatedButton.icon(
     icon: Icon(Icons.picture_as_pdf),
     label: Text('تصدير PDF'),
     onPressed: () => _httpClient.downloadFile(
       url: '/api/v1/exports/invoice-pdf/${invoice.id}/',
       fileName: 'فاتورة_${invoice.number}.pdf',
     ),
   )
   ```

---

## <a name="5"></a>المرحلة 5: الاختبارات الشاملة (Testing) — 7 أيام

### 5.1 اختبارات الوحدة للـ Backend (Unit Tests) (يوم 1-2)

#### هيكل الاختبارات:

```
backend/
├── conftest.py                    # Fixtures مشتركة
├── accounts/tests/
│   ├── test_models.py
│   ├── test_serializers.py
│   ├── test_views.py
│   └── test_auth_flow.py
├── cases/tests/
│   ├── test_models.py
│   ├── test_views.py
│   └── test_multi_tenancy.py
├── billing/tests/
│   ├── test_models.py
│   ├── test_middleware.py
│   ├── test_subscription_flow.py
│   └── test_payment_code.py
├── clients/tests/
│   ├── test_models.py
│   └── test_views.py
├── tasks/tests/
│   ├── test_models.py
│   └── test_kanban.py
├── laws/tests/
│   ├── test_models.py
│   └── test_search.py
├── chat/tests/
│   ├── test_models.py
│   └── test_websocket.py
├── documents/tests/
│   ├── test_upload.py
│   └── test_security.py
├── notifications/tests/
│   ├── test_models.py
│   └── test_signals.py
├── audit/tests/
│   └── test_middleware.py
└── backup/tests/
    └── test_tasks.py
```

#### أمثلة اختبارات محددة:

```python
# conftest.py
import pytest
from rest_framework.test import APIClient
from accounts.models import User
from firms.models import Firm

@pytest.fixture
def api_client():
    return APIClient()

@pytest.fixture
def firm():
    return Firm.objects.create(name='مكتب الاختبار', is_active=True)

@pytest.fixture
def lead_lawyer(firm):
    return User.objects.create_user(
        email='lawyer@test.com',
        password='testpass123',
        role='lead_lawyer',
        firm=firm,
    )

@pytest.fixture
def trainee(firm):
    return User.objects.create_user(
        email='trainee@test.com',
        password='testpass123',
        role='trainee',
        firm=firm,
    )

@pytest.fixture
def client_user(firm):
    return User.objects.create_user(
        email='client@test.com',
        password='testpass123',
        role='client',
        firm=firm,
    )

@pytest.fixture
def authenticated_client(api_client, lead_lawyer):
    api_client.force_authenticate(user=lead_lawyer)
    return api_client
```

```python
# accounts/tests/test_auth_flow.py
import pytest
from rest_framework import status

@pytest.mark.django_db
class TestAuthFlow:
    def test_login_success(self, api_client):
        response = api_client.post('/api/v1/auth/login/', {
            'email': 'lawyer@test.com',
            'password': 'testpass123',
        })
        assert response.status_code == status.HTTP_200_OK
        assert 'access' in response.data
        assert 'refresh' in response.data
        assert 'user' in response.data
        assert 'firms' in response.data
    
    def test_login_invalid_password(self, api_client):
        response = api_client.post('/api/v1/auth/login/', {
            'email': 'lawyer@test.com',
            'password': 'wrongpassword',
        })
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_token_refresh(self, api_client, lead_lawyer):
        # الحصول على refresh token
        login_resp = api_client.post('/api/v1/auth/login/', {
            'email': 'lawyer@test.com',
            'password': 'testpass123',
        })
        refresh = login_resp.data['refresh']
        
        # تحديث التوكن
        response = api_client.post('/api/v1/auth/refresh/', {
            'refresh': refresh,
        })
        assert response.status_code == status.HTTP_200_OK
        assert 'access' in response.data
```

```python
# cases/tests/test_multi_tenancy.py
@pytest.mark.django_db
class TestMultiTenancy:
    def test_cannot_access_other_firm_case(self, authenticated_client, firm):
        # إنشاء قضية في مكتب آخر
        other_firm = Firm.objects.create(name='مكتب آخر')
        other_case = Case.objects.create(
            firm=other_firm,
            title='قضية سرية',
            client=Client.objects.create(name='موكل', firm=other_firm),
        )
        
        response = authenticated_client.get(f'/api/v1/cases/{other_case.id}/')
        assert response.status_code == status.HTTP_404_NOT_FOUND  # أو 403
    
    def test_trainee_cannot_create_client(self, api_client, trainee):
        api_client.force_authenticate(user=trainee)
        response = api_client.post('/api/v1/clients/', {
            'name': 'موكل جديد',
            'phone': '777777777',
        })
        assert response.status_code == status.HTTP_403_FORBIDDEN
```

```python
# billing/tests/test_subscription_flow.py
@pytest.mark.django_db
class TestSubscriptionMiddleware:
    def test_expired_subscription_blocks_create(self, api_client, firm, lead_lawyer):
        # إنشاء اشتراك منتهي
        plan = Plan.objects.create(name='Basic', price_yer=500, duration='monthly')
        Subscription.objects.create(
            firm=firm,
            plan=plan,
            end_date=datetime.now() - timedelta(days=1),  # منتهي
        )
        
        api_client.force_authenticate(user=lead_lawyer)
        response = api_client.post('/api/v1/cases/', {
            'title': 'قضية جديدة',
        })
        
        # يجب أن يمنع الـ Middleware الإنشاء
        assert response.status_code == status.HTTP_403_FORBIDDEN
    
    def test_active_subscription_allows_create(self, api_client, firm, lead_lawyer):
        plan = Plan.objects.create(name='Basic', price_yer=500, duration='monthly')
        Subscription.objects.create(
            firm=firm,
            plan=plan,
            end_date=datetime.now() + timedelta(days=30),  # ساري
        )
        
        api_client.force_authenticate(user=lead_lawyer)
        response = api_client.post('/api/v1/cases/', {
            'title': 'قضية جديدة',
        })
        
        assert response.status_code == status.HTTP_201_CREATED
```

### 5.2 اختبارات الـ API (Integration Tests) (يوم 2-3)

```python
# backend/tests/test_api_integration.py
class TestFullWorkflow:
    """اختبار سير عمل كامل"""
    
    def test_complete_case_lifecycle(self, authenticated_client, firm):
        # 1. إضافة موكل
        client_resp = authenticated_client.post('/api/v1/clients/', {
            'name': 'أحمد محمد',
            'phone': '777777777',
            'email': 'ahmed@test.com',
        })
        assert client_resp.status_code == 201
        client_id = client_resp.data['id']
        
        # 2. إضافة قضية
        case_resp = authenticated_client.post('/api/v1/cases/', {
            'title': 'قضية اختبار',
            'client': client_id,
            'case_number': '2024/1',
            'court': 'محكمة أمانة العاصمة',
            'stage': 'investigation',
        })
        assert case_resp.status_code == 201
        case_id = case_resp.data['id']
        
        # 3. إضافة جلسة
        session_resp = authenticated_client.post(f'/api/v1/cases/{case_id}/sessions/', {
            'date': '2024-12-01T10:00:00Z',
            'location': 'قاعة 3',
            'notes': 'تم التأجيل',
        })
        assert session_resp.status_code == 201
        
        # 4. إضافة فاتورة
        invoice_resp = authenticated_client.post('/api/v1/invoices/', {
            'client': client_id,
            'case': case_id,
            'amount': 50000,
            'description': 'أتعاب تمهيدية',
        })
        assert invoice_resp.status_code == 201
        
        # 5. إضافة مهمة
        task_resp = authenticated_client.post('/api/v1/tasks/', {
            'title': 'تحضير المذكرة',
            'case': case_id,
            'priority': 'high',
            'due_date': '2024-11-30',
        })
        assert task_resp.status_code == 201
```

### 5.3 اختبارات الـ Flutter (Widget Tests) (يوم 3-5)

```dart
// test/providers/auth_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AuthProvider', () {
    test('initial state is uninitialized', () {
      final provider = AuthProvider();
      expect(provider.status, AuthStatus.uninitialized);
    });
    
    test('login changes state to authenticated', () async {
      final provider = AuthProvider();
      // Mock HTTP client
      provider.httpClient = MockHttpClient();
      when(
        provider.httpClient.post('/api/v1/auth/login/', any),
      ).thenAnswer((_) async => HttpResponse(
        statusCode: 200,
        data: {
          'user': {'id': 1, 'email': 'test@test.com', 'role': 'lead_lawyer'},
          'access': 'fake-access-token',
          'refresh': 'fake-refresh-token',
          'firms': [{'id': 1, 'name': 'مكتب اختبار'}],
        },
      ));
      
      await provider.login('test@test.com', 'password');
      expect(provider.status, AuthStatus.authenticated);
      expect(provider.user?['email'], 'test@test.com');
    });
  });
}
```

```dart
// test/widgets/login_screen_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('LoginScreen', () {
    testWidgets('shows validation error on empty fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChangeNotifierProvider(
            create: (_) => AuthProvider(),
            child: const LoginScreen(),
          ),
        ),
      );
      
      // الضغط على زر الدخول بدون إدخال بيانات
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();
      
      // التحقق من ظهور رسالة الخطأ
      expect(find.text('يرجى إدخال البريد الإلكتروني'), findsOneWidget);
      expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
    });
    
    testWidgets('navigates to register on button tap', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
          routes: {
            '/register': (context) => const RegisterScreen(),
          },
        ),
      );
      
      await tester.tap(find.text('إنشاء حساب جديد'));
      await tester.pumpAndSettle();
      
      expect(find.byType(RegisterScreen), findsOneWidget);
    });
  });
}
```

```dart
// test/widgets/cases_list_test.dart
void main() {
  group('CasesListScreen', () {
    testWidgets('shows loading indicator', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          CasesProvider(LoadingState()), // Mock
        ),
      );
      
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
    
    testWidgets('shows cases after loading', (tester) async {
      final provider = CasesProvider();
      provider.setCases([
        CaseModel(id: 1, title: 'قضية 1', status: 'active'),
        CaseModel(id: 2, title: 'قضية 2', status: 'pending'),
      ]);
      
      await tester.pumpWidget(createTestWidget(provider));
      
      expect(find.text('قضية 1'), findsOneWidget);
      expect(find.text('قضية 2'), findsOneWidget);
    });
    
    testWidgets('shows empty state when no cases', (tester) async {
      final provider = CasesProvider();
      provider.setCases([]);
      
      await tester.pumpWidget(createTestWidget(provider));
      
      expect(find.text('لا توجد قضايا'), findsOneWidget);
    });
  });
}
```

### 5.4 اختبارات الأمان (Security Tests) (يوم 5-6)

```python
# backend/tests/test_security.py
class TestSecurity:
    def test_sql_injection_on_search(self, authenticated_client):
        """اختبار حقن SQL"""
        response = authenticated_client.get(
            '/api/v1/search/',
            {'q': "'; DROP TABLE cases_case; --"}
        )
        # يجب ألا يتأثر النظام
        assert response.status_code in [200, 400]
        
    def test_xss_on_case_title(self, authenticated_client):
        """اختبار XSS"""
        response = authenticated_client.post('/api/v1/cases/', {
            'title': '<script>alert("xss")</script>',
            'client': 1,
        })
        assert response.status_code == 201
        assert '<script>' not in response.data['title']  # مفترض الهروب
    
    def test_jwt_blacklist(self, api_client, lead_lawyer):
        """اختبار إبطال التوكن"""
        api_client.force_authenticate(user=lead_lawyer)
        
        # تسجيل الخروج
        api_client.post('/api/v1/auth/logout/', {
            'refresh': 'some-refresh-token',
        })
        
        # محاولة استخدام التوكن بعد الإبطال
        response = api_client.get('/api/v1/cases/')
        assert response.status_code == 401
    
    def test_rate_limiting(self, api_client):
        """اختبار تحديد معدل الطلبات"""
        for _ in range(101):  # الحد 100/ساعة للمجهول
            response = api_client.post('/api/v1/auth/login/', {
                'email': 'test@test.com',
                'password': 'wrong',
            })
        # الطلب 101 يجب أن يُرفض
        assert response.status_code == 429  # Too Many Requests
```

### 5.5 اختبارات الأداء (Performance Tests) (يوم 6-7)

1. إنشاء اختبارات تحميل باستخدام `locust`:
   ```python
   # backend/tests/locustfile.py
   from locust import HttpUser, task, between
   
   class MizanUser(HttpUser):
       wait_time = between(1, 5)
       
       def on_start(self):
           self.client.post('/api/v1/auth/login/', {
               'email': 'loadtest@test.com',
               'password': 'testpass123',
           })
       
       @task(3)
       def view_cases(self):
           self.client.get('/api/v1/cases/')
       
       @task(2)
       def view_clients(self):
           self.client.get('/api/v1/clients/')
       
       @task(1)
       def search_laws(self):
           self.client.get('/api/v1/laws/?search=قانون')
       
       @task(1)
       def create_task(self):
           self.client.post('/api/v1/tasks/', {
               'title': 'مهمة اختبار',
               'priority': 'medium',
           })
   ```

2. تشغيل اختبارات الحمل:
   ```bash
   locust -f backend/tests/locustfile.py --host=https://mizan.ye --users=100 --spawn-rate=10
   ```

3. أهداف الأداء:
   - زمن استجابة API < 500ms (لـ 95% من الطلبات)
   - لا يزيد استخدام CPU عن 70%
   - لا يزيد استخدام RAM عن 80%
   - دعم 100 مستخدم متزامن دون أخطاء

### 5.6 إنشاء سكربت اختبار آلي واحد (يوم 7)

```bash
# backend/run_all_tests.sh
#!/bin/bash
set -e

echo "🧪 تشغيل جميع اختبارات ميزان القانوني"
echo "======================================"
echo ""

# 1. اختبارات Django
echo "[1/4] اختبارات Django..."
cd backend
python -m pytest --verbosity=2 --cov=. --cov-report=html --cov-report=term
cd ..

# 2. تحليل Flutter
echo "[2/4] تحليل Flutter..."
cd yemen_legal_platform
flutter analyze
cd ..

# 3. اختبارات Flutter
echo "[3/4] اختبارات Flutter..."
cd yemen_legal_platform
flutter test --coverage
cd ..

# 4. فحص أمان
echo "[4/4] فحص أمان..."
cd backend
python manage.py check --deploy
cd ..

echo ""
echo "✅ جميع الاختبارات اكتملت"
```

---

## <a name="6"></a>المرحلة 6: التوثيق والتدريب (Documentation & Training) — 3 أيام

### 6.1 دليل المستخدم (يوم 1)

إنشاء `docs/user_guide/`:

1. `docs/user_guide/index.md` — نظرة عامة
2. `docs/user_guide/login.md` — كيفية تسجيل الدخول
3. `docs/user_guide/dashboard.md` — شرح لوحة التحكم
4. `docs/user_guide/cases.md` — إدارة القضايا
5. `docs/user_guide/clients.md` — إدارة الموكلين
6. `docs/user_guide/invoices.md` — الفواتير والمدفوعات
7. `docs/user_guide/laws.md` — الموسوعة القانونية
8. `docs/user_guide/reports.md` — التقارير
9. `docs/user_guide/subscription.md` — الاشتراكات والخطط

### 6.2 دليل المطور (يوم 1-2)

إنشاء `docs/developer_guide/`:

1. `docs/developer_guide/setup.md` — كيفية تشغيل المشروع محليًا
2. `docs/developer_guide/architecture.md` — شرح البنية التقنية
3. `docs/developer_guide/api.md` — توثيق API (مع الإشارة إلى Swagger)
4. `docs/developer_guide/new_app.md` — كيفية إضافة تطبيق Django جديد
5. `docs/developer_guide/new_feature.md` — كيفية إضافة ميزة Flutter جديدة
6. `docs/developer_guide/testing.md` — كيفية كتابة وتشغيل الاختبارات
7. `docs/developer_guide/deployment.md` — كيفية النشر

### 6.3 تحديث ملف README (يوم 2)

تحديث `README.md` ليشمل:
- شعار المشروع
- لقطات شاشة
- روابط التحميل (APK, Windows Installer, Web)
- تعليمات سريعة للتشغيل
- روابط الدعم

### 6.4 شاشة "حول" في التطبيق (يوم 2-3)

إنشاء `lib/features/about/presentation/screens/about_screen.dart`:
```dart
class AboutScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('حول الميزان القانوني')),
      body: Center(
        child: Column(
          children: [
            Image.asset('assets/logo.png', width: 120),
            SizedBox(height: 16),
            Text('الميزان القانوني v1.0.0', style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: 8),
            Text('نظام إدارة قانوني متكامل للمكاتب اليمنية'),
            SizedBox(height: 24),
            Text('© 2026 الميزان القانوني. جميع الحقوق محفوظة.'),
          ],
        ),
      ),
    );
  }
}
```

---

## <a name="7"></a>المرحلة 7: الإطلاق والتسويق (Launch & Marketing) — 5 أيام

### 7.1 فحص ما قبل الإطلاق (Pre-Launch Checklist) (يوم 1)

```markdown
## ✅ قائمة فحص ما قبل الإطلاق

### الأمان
- [ ] DEBUG=False في الإنتاج
- [ ] SECRET_KEY فريد وقوي
- [ ] ALLOWED_HOSTS محدد
- [ ] HTTPS مفعل مع SSL
- [ ] JWT ACCESS_TOKEN_LIFETIME = 15 دقيقة
- [ ] معدل الطلبات (Rate Limiting) مفعل
- [ ] تم تشغيل `python manage.py check --deploy` بدون أخطاء
- [ ] جميع مفاتيح API في .env
- [ ] .env مضاف إلى .gitignore

### البيانات
- [ ] نسخة احتياطية حديثة من قاعدة البيانات
- [ ] جميع الترحيلات تم تطبيقها
- [ ] البيانات التجريبية (Seed data) محذوفة
- [ ] حسابات الاختبار محذوفة أو معطلة

### البنية التحتية
- [ ] خادم VPS يعمل
- [ ] Docker Compose يعمل
- [ ] Nginx مهيأ مع SSL
- [ ] PostgreSQL يعمل مع Connection Pooling
- [ ] Redis يعمل
- [ ] Celery Worker يعمل
- [ ] Celery Beat يعمل
- [ ] Sentry متصل
- [ ] النسخ الاحتياطي التلقائي مفعل
- [ ] مراقبة Uptime مفعلة

### التطبيق
- [ ] Windows Build ينجح
- [ ] Android APK يبني بنجاح (عبر CI)
- [ ] Web PWA يعمل على متصفح بدون CanvasKit
- [ ] جميع الروابط تعمل
- [ ] جميع الترجمات مكتملة (AR/EN)
- [ ] جميع الأدوار الأربعة تم اختبارها
- [ ] 2FA يعمل
- [ ] الدفع اليمني يعمل
```

### 7.2 إنشاء صفحة هبوط (Landing Page) (يوم 1-2)

إنشاء `website/` في الجذر:
```html
<!-- website/index.html -->
<!DOCTYPE html>
<html dir="rtl" lang="ar">
<head>
    <title>الميزان القانوني — نظام إدارة المكاتب القانونية</title>
    <meta name="description" content="أول نظام إدارة قانوني يمني متكامل">
    <style>
        /* نفس ألوان التطبيق: داكن + ذهبي */
        body { background: #0D1B2A; color: #fff; font-family: 'Cairo', sans-serif; }
        .gold { color: #D4AF37; }
        .btn { background: #D4AF37; color: #0D1B2A; padding: 12px 32px; border-radius: 8px; }
    </style>
</head>
<body>
    <header>
        <h1><span class="gold">⚖️ الميزان</span> القانوني</h1>
        <p>نظام متكامل لإدارة مكاتب المحاماة في اليمن</p>
        <a href="#" class="btn">حمّل التطبيق الآن</a>
    </header>
    <!-- مميزات، خطط أسعار، تواصل -->
</body>
</html>
```

### 7.3 إنشاء حسابات التواصل (يوم 2)

1. **واتساب بزنس**: `+967 XXX XXX XXX` — للدعم الفني
2. **تيليجرام**: قناة `@mizan_ye` — للإعلانات والتحديثات
3. **إيميل دعم**: `support@mizan.ye`

### 7.4 الإطلاق التجريبي (Beta Launch) (يوم 3)

1. دعوة 5-10 مكاتب محاماة يمنية للتجربة المجانية
2. جمع الملاحظات عبر استبيان Google Forms
3. متابعة الأخطاء عبر Sentry
4. تطبيق التحسينات السريعة

### 7.5 الإطلاق الرسمي (Official Launch) (يوم 4-5)

1. نشر الإعلان في مجموعات المحامين على واتساب وفيسبوك
2. إرسال بريد إلكتروني للقائمة البريدية
3. نشر روابط التحميل:
   - **Android APK**: رابط GitHub Releases
   - **Windows Installer**: رابط GitHub Releases
   - **Web PWA**: `https://app.mizan.ye`
4. تفعيل أولى الاشتراكات المدفوعة

---

## <a name="8"></a>المرحلة 8: التطوير المستقبلي لما بعد الإطلاق (Post-Launch)

### 8.1 الإصدار 1.1 (شهر 1 بعد الإطلاق)
- دفع إلكتروني آلي (عند توفر API يمني)
- تحليلات متقدمة (Power BI / Metabase)
- نسخة iOS (عبر Codemagic CI)
- إشعارات Firebase FCM

### 8.2 الإصدار 1.2 (شهر 2)
- دعم كامل للـ Offline Mode
- تطبيق موبايل طبيعي (بدون APK مع Gradle)
- تكامل مع بوابة الحكومة الإلكترونية اليمنية
- إصدار API عام للمطورين

### 8.3 الإصدار 2.0 (شهر 3-4)
- الذكاء الاصطناعي لتلخيص القضايا
- التعرف على المستندات (OCR)
- التوقيع الإلكتروني المعتمد
- محادثات فيديو عبر WebRTC

### 8.4 الإصدار 3.0 (شهر 6+)
- سوق النماذج القانونية (Template Marketplace)
- شبكة اجتماعية للمحامين
- ربط مع البنوك اليمنية
- تطبيقات مخصصة للمحاكم اليمنية

---

## <a name="appendices"></a>الملاحق

### الملحق أ: قائمة بجميع ملفات المشروع ووظائفها

#### backend/ (Django — 15 تطبيقًا + 3 أدوات)

| الملف/المجلد | الوظيفة | الحالة |
|-------------|---------|--------|
| `accounts/` | إدارة المستخدمين، المصادقة، 2FA | ✅ كامل |
| `firms/` | المكاتب القانونية (Multi-Tenant) | ✅ كامل |
| `cases/` | القضايا والجلسات | ✅ كامل |
| `clients/` | الموكلين والعملاء | ✅ كامل |
| `invoices/` | الفواتير وبنودها | ✅ كامل |
| `documents/` | المستندات والملفات | ✅ كامل |
| `tasks/` | المهام ولوحات كانبان | ✅ كامل |
| `laws/` | القوانين والمواد (3,743 مادة) | ✅ كامل |
| `billing/` | الفوترة والاشتراكات والدفع اليمني | ✅ كامل |
| `chat/` | المحادثات (REST + WebSocket) | ✅ كامل |
| `notifications/` | الإشعارات وأجهزة المستخدمين | ✅ كامل |
| `calendar_app/` | أحداث التقويم | ✅ كامل |
| `audit/` | سجل التدقيق (Middleware) | ✅ كامل |
| `backup/` | النسخ الاحتياطي (Celery Tasks) | ✅ كامل |
| `ai/` | وسيط OpenAI | ✅ كامل |
| `admin_dashboard/` | لوحة تحكم إضافية | ✅ كامل |
| `core/` | أدوات أساسية (Base Views, Middleware) | ✅ كامل |
| `exports/` | تصدير Excel/CSV | ✅ كامل |
| `stats/` | إحصائيات | ✅ كامل |
| `mizan_backend/` | إعدادات المشروع (settings, urls, wsgi, asgi, celery) | ✅ كامل |

#### yemen_legal_platform/ (Flutter)

| المسار | الوظيفة | الحالة |
|-------|---------|--------|
| `lib/main.dart` | نقطة الدخول (19 Provider) | ✅ كامل |
| `lib/core/constants/` | ثوابت API والألوان | ✅ كامل |
| `lib/core/network/http_client.dart` | اتصال HTTP مع JWT Refresh | ✅ كامل |
| `lib/core/routing/app_router.dart` | 55 مسارًا مع Role Guard | ✅ كامل |
| `lib/core/theme/app_theme.dart` | سمة داكنة + ذهبية | ✅ كامل |
| `lib/core/services/openai_service.dart` | وسيط AI (عبر backend) | ✅ كامل |
| `lib/core/storage/secure_storage.dart` | تخزين آمن للتوكنات | ✅ كامل |
| `lib/shared/providers/` | 7 مزودات مشتركة | ✅ كامل |
| `lib/shared/widgets/` | أزرار رجوع، خروج، تحميل، خطأ | ✅ كامل |
| `lib/features/auth/` | 4 شاشات تسجيل دخول | ✅ كامل |
| `lib/features/cases/` | 3 شاشات قضايا | ✅ كامل |
| `lib/features/clients/` | 3 شاشات موكلين | ✅ كامل |
| `lib/features/tasks/` | 3 شاشات مهام (Kanban) | ✅ كامل |
| `lib/features/invoices/` | 2 شاشة فواتير | ✅ كامل |
| `lib/features/documents/` | 2 شاشة مستندات | ✅ كامل |
| `lib/features/chat/` | 2 شاشة محادثات | ✅ كامل |
| `lib/features/laws/` | 5 شاشات قوانين | ✅ كامل |
| `lib/features/engineer/` | 6 شاشات مهندس | ✅ كامل |
| `lib/features/lead_lawyer/` | 12 شاشة محامٍ رئيسي | ✅ كامل |
| `lib/features/trainee/` | 4 شاشات متدرب (تنتظر CaseUpdate) | 🔄 ناقصة |
| `lib/features/client/` | 4 شاشات موكل (تنتظر CaseUpdate) | 🔄 ناقصة |
| `lib/features/ai/` | شاشة المساعد الذكي | ✅ كامل |
| `lib/features/calendar/` | شاشة التقويم | ✅ كامل |
| `lib/features/library/` | 2 شاشة مكتبة | ✅ كامل |
| `lib/l10n/` | ترجمة AR/EN (301 سلسلة) | ✅ كامل |

#### Infrastructure/ (البنية التحتية)

| الملف | الوظيفة | الحالة |
|------|---------|--------|
| `Dockerfile` | بناء حاوية Django/Gunicorn | ✅ كامل |
| `docker-compose.yml` | منصة 5 خدمات (PG, Redis, Django, Celery, Nginx) | ✅ كامل |
| `nginx.conf` | Nginx reverse proxy مع SSL | ✅ كامل |
| `.env.prod` | متغيرات بيئة الإنتاج | ✅ كامل (يحتاج تحديث) |
| `.github/workflows/deploy.yml` | CI/CD Pipeline | ✅ كامل |
| `deploy_vps.sh` | نشر آلي لـ VPS | ✅ كامل |
| `deploy_pythonanywhere.sh` | نشر لـ PythonAnywhere | ✅ كامل |
| `build_windows.bat` | بناء Windows (batch) | ✅ كامل |
| `build_windows.ps1` | بناء Windows (PowerShell) | ✅ كامل |
| `installer.iss` | Inno Setup Installer | ✅ كامل |
| `tunnel_manager.py` | نفق عام للاختبار | ✅ كامل |

### الملحق ب: مصفوفة المستخدمين والأدوار

| الدور | الصلاحيات | الشاشات |
|-------|-----------|---------|
| **مهندس (engineer)** | كل شيء — إدارة النظام، المكاتب، الاشتراكات، سجل التدقيق | 6 شاشات |
| **محامٍ رئيسي (lead_lawyer)** | إدارة القضايا، الموكلين، الفواتير، المهام، الموظفين، التقارير | 12 شاشة |
| **متدرب (trainee)** | عرض القضايا والمهام، إضافة تحديثات (CaseUpdate) | 4 شاشات |
| **موكل (client)** | عرض قضاياه، التحديثات، الفواتير، المواعيد، المحادثات | 5 شاشات |

### الملحق ج: خطة الطوارئ (Disaster Recovery)

1. **انهيار الخادم** → استعادة من S3 backup → أقل من 30 دقيقة
2. **اختراق أمني** → إبطال جميع التوكنات → تغيير SECRET_KEY → مراجعة Audit Log
3. **فقدان قاعدة البيانات** → تحميل آخر نسخة من S3 → `pg_restore` → أقل من 1 ساعة
4. **هجوم DDoS** → تفعيل Cloudflare DDoS Protection → تقييد IPs المخالفة
5. **انقطاع الإنترنت في اليمن** → المستخدمون يستخدمون Offline Mode → المزامنة عند عودة الإنترنت

### الملحق د: ميزانية التشغيل الشهرية

| البند | التكلفة (دولار/شهر) |
|------|--------------------|
| خادم VPS (Hetzner CX22) | ~$5 |
| PostgreSQL (ضمن VPS) | $0 |
| Redis (ضمن VPS) | $0 |
| Sentry (مجاني) | $0 |
| UpTimeRobot (مجاني) | $0 |
| Backblaze B2 (نسخ احتياطي) | ~$1 |
| اسم النطاق mizan.ye | ~$0.5 |
| SendGrid (بريد إلكتروني — مجاني 100/يوم) | $0 |
| **الإجمالي** | **~$6.5/شهر** |

---

## خاتمة

هذه الخارطة تغطي **كل خطوة** مطلوبة لنقل "ميزان القانوني" من مرحلة التطوير إلى الإنتاج التجاري الكامل. المدة التقديرية للإنجاز: **45 يومًا** (7 أسابيع) بوتيرة عمل منتظمة.

**الخلاصة:** المشروع جاهز تقنيًا بنسبة ~93%، ويحتاج إلى ~7% إضافية من الجهد المركز ليصبح منتجًا تجاريًا كاملًا جاهزًا للبيع.

> ⚖️ **"ميزان القانوني"** — أول نظام إدارة قانوني يمني متكامل، مصمم خصيصًا للسوق اليمني، بقوانينه، ورياله، وطريقته في العمل.
