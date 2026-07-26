#!/bin/bash
set -e

echo "🚀 ميزان القانوني - نشر على VPS"
echo "=================================="

# Install Docker
if ! command -v docker &> /dev/null; then
    echo "📦 تثبيت Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
fi

# Clone/Pull repo
if [ ! -d /opt/mizan ]; then
    echo "📥 تحميل المشروع..."
    sudo mkdir -p /opt/mizan
    sudo git clone https://github.com/almizanlawl/mizan-platform.git /opt/mizan
fi

cd /opt/mizan

# Create .env.prod
if [ ! -f .env.prod ]; then
    echo "🔐 إنشاء ملف البيئة..."
    cat > .env.prod << 'EOF'
DEBUG=False
SECRET_KEY=$(python3 -c "import secrets; print(secrets.token_urlsafe(50))")
DATABASE_URL=postgres://mizan:mizan2026@db:5432/mizan
CELERY_BROKER_URL=redis://redis:6379/0
DJANGO_ALLOWED_HOSTS=mizan.ye,www.mizan.ye
EMAIL_HOST_USER=
EMAIL_HOST_PASSWORD=
EOF
fi

# Build and run
echo "🏗️ بناء الخدمات..."
docker compose build --no-cache backend
docker compose up -d

# Run migrations
echo "🗄️ تشغيل الترحيلات..."
docker compose exec -T backend python manage.py migrate --noinput
docker compose exec -T backend python manage.py collectstatic --noinput

echo ""
echo "✅ تم النشر بنجاح!"
echo "🌐 الموقع: https://mizan.ye"
echo "📊 لوحة التحكم: https://mizan.ye/admin/"
