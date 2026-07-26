from rest_framework import permissions

class IsTenantMember(permissions.BasePermission):
    """
    Validates that request.user.firm matches the target object's firm (Multi-Tenant Isolation).
    """
    def has_permission(self, request, view):
        return bool(request.user and request.user.is_authenticated and request.user.firm)

    def has_object_permission(self, request, view, obj):
        if not request.user or not request.user.is_authenticated:
            return False
        if request.user.is_staff or request.user.role == 'engineer':
            return True
        obj_firm = getattr(obj, 'firm', None)
        if not obj_firm and hasattr(obj, 'case') and hasattr(obj.case, 'firm'):
            obj_firm = obj.case.firm
        return obj_firm == request.user.firm


class IsClientOwner(permissions.BasePermission):
    """
    Ensures Clients can ONLY read/interact with records where case.client or client matches the user.
    """
    def has_permission(self, request, view):
        return bool(request.user and request.user.is_authenticated)

    def has_object_permission(self, request, view, obj):
        user = request.user
        if user.is_staff or user.role in ['lead_lawyer', 'engineer', 'admin']:
            return True
        if user.role == 'client':
            # Check if obj is Case, Client, Invoice, Consultation, etc.
            if hasattr(obj, 'client'):
                client = obj.client
                if client and (client.user == user or client.email == user.email):
                    return True
            if hasattr(obj, 'user') and obj.user == user:
                return True
        return False


class IsAssignedTrainee(permissions.BasePermission):
    """
    Ensures Trainees can ONLY view/update cases or tasks assigned to them.
    """
    def has_permission(self, request, view):
        return bool(request.user and request.user.is_authenticated)

    def has_object_permission(self, request, view, obj):
        user = request.user
        if user.is_staff or user.role in ['lead_lawyer', 'engineer', 'admin']:
            return True
        if user.role == 'trainee':
            if hasattr(obj, 'assigned_to') and obj.assigned_to == user:
                return True
            if hasattr(obj, 'case') and hasattr(obj.case, 'assigned_to') and obj.case.assigned_to == user:
                return True
        return False


class TenantScopedQuerySetMixin:
    """
    Central QuerySet Filtering Mixin for Multi-Tenant and Role-Based Filtering.
    """
    def get_queryset(self):
        user = self.request.user
        if not user or not user.is_authenticated:
            return super().get_queryset().none()

        base_qs = super().get_queryset()
        
        # Tenant isolation
        if hasattr(self.model_class, 'firm') and user.firm:
            base_qs = base_qs.filter(firm=user.firm)
        elif hasattr(self.model_class, 'case') and user.firm:
            base_qs = base_qs.filter(case__firm=user.firm)

        role = getattr(user, 'role', '').lower()
        if role == 'client':
            if hasattr(self.model_class, 'client'):
                from clients.models import Client
                client_obj = Client.objects.filter(user=user).first()
                if client_obj:
                    return base_qs.filter(client=client_obj)
                return base_qs.filter(client__email=user.email)
            return base_qs.none()
        elif role == 'trainee':
            if hasattr(self.model_class, 'assigned_to'):
                return base_qs.filter(assigned_to=user)
            elif hasattr(self.model_class, 'case'):
                return base_qs.filter(case__assigned_to=user)
            return base_qs
        elif role in ['lead_lawyer', 'engineer', 'admin', 'lawyer', 'main_lawyer']:
            return base_qs

        return base_qs.none()
