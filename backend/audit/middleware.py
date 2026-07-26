import json
from django.utils import timezone
from .models import AuditLog

EXEMPT_MODELS = ['AuditLog', 'LogEntry', 'Session', 'Permission', 'ContentType']

class AuditMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        if not request.user.is_authenticated:
            return self.get_response(request)

        response = self.get_response(request)

        if request.method in ('POST', 'PUT', 'PATCH', 'DELETE'):
            self._log(request, response)

        return response

    def _log(self, request, response):
        if response.status_code >= 400:
            return

        view = getattr(request, 'resolver_match', None)
        if not view:
            return

        view_func = getattr(view, 'func', None)
        if not view_func:
            return

        viewset = getattr(view_func, 'view_class', None) if hasattr(view_func, 'view_class') else None
        if not viewset:
            return

        model_class = getattr(viewset, 'model', None) or getattr(getattr(viewset, 'serializer_class', None), 'Meta', None)
        if not model_class or not hasattr(model_class, 'model'):
            return

        model = getattr(model_class, 'model', None) if hasattr(model_class, 'model') else model_class
        if not model:
            return

        model_name = model.__name__
        if model_name in EXEMPT_MODELS:
            return

        action_map = {'POST': 'create', 'PUT': 'update', 'PATCH': 'update', 'DELETE': 'delete'}
        action = action_map.get(request.method, 'update')

        object_id = None
        object_repr = ''
        if view.kwargs:
            pk = view.kwargs.get('pk')
            if pk:
                try:
                    obj = model.objects.get(pk=pk)
                    object_id = obj.pk
                    object_repr = str(obj)[:255]
                except:
                    object_id = pk

        details = {}
        if request.method in ('POST', 'PUT', 'PATCH'):
            try:
                body = json.loads(request.body) if request.body else {}
                if isinstance(body, dict):
                    if action == 'create':
                        details['created_fields'] = list(body.keys())
                    else:
                        details['updated_fields'] = list(body.keys())
            except:
                pass

        ip = request.META.get('REMOTE_ADDR', '')

        AuditLog.objects.create(
            firm=request.user.firm,
            user=request.user,
            action=action,
            model_name=model_name,
            object_id=object_id,
            object_repr=object_repr,
            details=details,
            ip_address=ip,
        )
