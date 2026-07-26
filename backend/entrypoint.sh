#!/bin/sh
set -e

echo "🚀 Starting Mizan Legal Platform Backend..."

echo "⏳ Waiting for PostgreSQL database connection..."
python - << END
import sys
import time
import psycopg2
import os
from urllib.parse import urlparse

database_url = os.environ.get("DATABASE_URL")
if database_url:
    url = urlparse(database_url)
    dbname = url.path[1:]
    user = url.username
    password = url.password
    host = url.hostname
    port = url.port or 5432
else:
    dbname = os.environ.get("DB_NAME", "mizan")
    user = os.environ.get("DB_USER", "mizan")
    password = os.environ.get("DB_PASSWORD", "")
    host = os.environ.get("DB_HOST", "localhost")
    port = os.environ.get("DB_PORT", "5432")

max_retries = 30
retry_interval = 2

for attempt in range(1, max_retries + 1):
    try:
        conn = psycopg2.connect(
            dbname=dbname,
            user=user,
            password=password,
            host=host,
            port=port
        )
        conn.close()
        print("✅ Database is ready and accepting connections!")
        sys.exit(0)
    except Exception as e:
        print(f"🔄 Database not ready yet (attempt {attempt}/{max_retries}): {e}")
        time.sleep(retry_interval)

print("❌ Error: Database connection timeout.")
sys.exit(1)
END

echo "📦 Running database migrations..."
python manage.py migrate --noinput

echo "🌱 Seeding initial data (if scripts exist)..."
if [ -f "create_demo_firm.py" ]; then
    python create_demo_firm.py || true
fi
if [ -f "create_test_accounts.py" ]; then
    python create_test_accounts.py || true
fi

echo "🎨 Collecting static files..."
python manage.py collectstatic --noinput

echo "🔥 Starting Gunicorn server on port ${PORT:-8000}..."
exec gunicorn mizan_backend.wsgi:application --bind 0.0.0.0:${PORT:-8000} --workers 3 --timeout 120 --access-logfile - --error-logfile -
