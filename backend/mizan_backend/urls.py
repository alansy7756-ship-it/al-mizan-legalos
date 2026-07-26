import os
from django.contrib import admin
from django.urls import path, include, re_path
from django.conf import settings
from django.conf.urls.static import static
from django.conf.urls.i18n import i18n_patterns
from django.http import HttpResponse, FileResponse
from django.views.decorators.csrf import csrf_exempt
from rest_framework import permissions
from rest_framework.response import Response
from rest_framework.decorators import api_view, permission_classes
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView, SpectacularRedocView

WEBSITE_DIR = os.path.join(settings.BASE_DIR, '..', 'website')
APP_DIR = os.path.join(WEBSITE_DIR, 'app')

def serve_app(request, path=''):
    """Serve the Flutter web app (SPA fallback to index.html)."""
    if not path:
        file_path = os.path.join(APP_DIR, 'index.html')
    else:
        file_path = os.path.join(APP_DIR, path)
        if os.path.isdir(file_path):
            file_path = os.path.join(file_path, 'index.html')
    if os.path.exists(file_path) and os.path.isfile(file_path):
        ext = os.path.splitext(file_path)[1]
        content_types = {
            '.html': 'text/html; charset=utf-8',
            '.js': 'application/javascript',
            '.css': 'text/css',
            '.png': 'image/png',
            '.json': 'application/json',
            '.wasm': 'application/wasm',
        }
        ct = content_types.get(ext, 'application/octet-stream')
        with open(file_path, 'rb') as f:
            return HttpResponse(f.read(), content_type=ct)
    # SPA fallback
    fallback = os.path.join(APP_DIR, 'index.html')
    if os.path.exists(fallback):
        with open(fallback, 'r', encoding='utf-8') as f:
            return HttpResponse(f.read())
    return HttpResponse('تطبيق الويب غير متاح', status=404)

def home_view(request):
    """Serve the main marketing website."""
    index_path = os.path.join(WEBSITE_DIR, 'index.html')
    if os.path.exists(index_path):
        with open(index_path, 'r', encoding='utf-8') as f:
            return HttpResponse(f.read())
    return HttpResponse("مرحباً بك في ميزان القانوني", content_type="text/plain; charset=utf-8")

@csrf_exempt
def download_apk(request):
    """Serve the Android APK file for download."""
    apk_path = os.path.join(WEBSITE_DIR, 'downloads', 'mizan-legal-v1.0.apk')
    if os.path.exists(apk_path):
        response = FileResponse(
            open(apk_path, 'rb'),
            as_attachment=True,
            filename='mizan-legal-v1.0.apk',
            content_type='application/vnd.android.package-archive',
        )
        response['Content-Length'] = os.path.getsize(apk_path)
        return response
    return HttpResponse('الملف غير موجود', status=404)

@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def health_view(request):
    """Health check endpoint to verify API and database connectivity."""
    from django.utils import timezone
    from django.db import connection
    db_status = "connected"
    try:
        connection.ensure_connection()
    except Exception as e:
        db_status = f"disconnected: {str(e)}"
    return Response({
        "status": "ok",
        "database": db_status,
        "timestamp": timezone.now().isoformat()
    })

@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def search_view(request):
    user = request.user
    from django.contrib.auth import get_user_model
    from laws.models import Law, Article
    from cases.models import Case
    from clients.models import Client
    from tasks.models import Task
    from documents.models import Document
    from accounts.models import User

    def filter_by_firm(qs):
        return qs.filter(firm=user.firm) if hasattr(qs.model, 'firm') else qs

    model = request.query_params.get('model', 'all')
    status_filter = request.query_params.get('status')
    date_from = request.query_params.get('date_from')
    date_to = request.query_params.get('date_to')
    assigned = request.query_params.get('assigned_to')

    results = {}
    limit = int(request.query_params.get('limit', 10))

    search_defs = {
        'clients': Client.objects.filter(firm=user.firm).filter(name__icontains=query).values('id', 'name', 'phone', 'email') if query else Client.objects.filter(firm=user.firm),
        'cases': Case.objects.filter(firm=user.firm).filter(title__icontains=query).values('id', 'title', 'case_number', 'status', 'client__name') if query else Case.objects.filter(firm=user.firm),
        'tasks': Task.objects.filter(firm=user.firm).filter(title__icontains=query).values('id', 'title', 'status', 'priority', 'due_date') if query else Task.objects.filter(firm=user.firm),
        'documents': Document.objects.filter(firm=user.firm).filter(title__icontains=query).values('id', 'title', 'file_type', 'created_at') if query else Document.objects.filter(firm=user.firm),
    }

    if model != 'all':
        search_defs = {model: search_defs.get(model)}

    for key, qs in search_defs.items():
        if status_filter and hasattr(qs.model, 'status'):
            qs = qs.filter(status=status_filter)
        if date_from and hasattr(qs.model, 'created_at'):
            qs = qs.filter(created_at__gte=date_from)
        if date_to and hasattr(qs.model, 'created_at'):
            qs = qs.filter(created_at__lte=date_to)
        if assigned and hasattr(qs.model, 'assigned_to'):
            qs = qs.filter(assigned_to=assigned)
        results[key] = list(qs[:limit])

    if model == 'all' or model == 'laws':
        results['laws'] = []
        results['articles'] = []
        if query:
            results['laws'] = list(Law.objects.filter(title__icontains=query).values('id', 'title', 'law_number', 'year')[:limit])
            results['articles'] = list(Article.objects.filter(content__icontains=query).values('id', 'number', 'title', 'law__title')[:limit])

    return Response(results)

urlpatterns = [
    path('i18n/', include('django.conf.urls.i18n')),
    path('', home_view, name='home'),
    path('download/', download_apk, name='download_apk'),
    # Flutter web app SPA (with base-href=/app/)
    re_path(r'^app/(?P<path>.*)$', serve_app, name='app'),
    path('app/', serve_app, name='app_root'),
    path('admin/dashboard/', include('admin_dashboard.urls')),
    path('admin/', admin.site.urls),
    path('api/health/', health_view, name='health_check'),
    path('api/v1/health/', health_view, name='health_check_v1'),
    path('api/v1/auth/', include('accounts.urls')),
    path('api/v1/firms/', include('firms.urls')),
    path('api/v1/laws/', include('laws.urls')),
    path('api/v1/clients/', include('clients.urls')),
    path('api/v1/cases/', include('cases.urls')),
    path('api/v1/tasks/', include('tasks.urls')),
    path('api/v1/invoices/', include('invoices.urls')),
    path('api/v1/documents/', include('documents.urls')),
    path('api/v1/chat/', include('chat.urls')),
    path('api/v1/audit/', include('audit.urls')),
    path('api/v1/notifications/', include('notifications.urls')),
    path('api/v1/billing/', include('billing.urls')),
    path('api/v1/calendar/', include('calendar_app.urls')),
    path('api/v1/statistics/', include('stats.urls')),
    path('api/v1/exports/', include('exports.urls')),
    path('api/v1/ai/', include('ai.urls')),
    path('api/v1/search/', search_view, name='search'),
    # Swagger/OpenAPI
    path('api/schema/', SpectacularAPIView.as_view(schema=None), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
    path('api/redoc/', SpectacularRedocView.as_view(url_name='schema'), name='redoc'),
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
