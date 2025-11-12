from rest_framework import permissions


class IsStaffOrReadOnly(permissions.BasePermission):
    """
    Custom permission to only allow staff to edit products.
    """

    def has_permission(self, request, view):
        if request.method in permissions.SAFE_METHODS:
            return True
        return request.user.is_authenticated and (request.user.is_staff or request.user.role in ['staff', 'admin'])


class IsAdminOrReadOnly(permissions.BasePermission):
    """
    Custom permission to only allow admin to perform certain actions.
    """

    def has_permission(self, request, view):
        if request.method in permissions.SAFE_METHODS:
            return True
        return request.user.is_authenticated and (request.user.is_superuser or request.user.role == 'admin')


class IsOwnerOrStaffOrReadOnly(permissions.BasePermission):
    """
    Custom permission to allow owners and staff to edit, others to read only.
    """

    def has_object_permission(self, request, view, obj):
        if request.method in permissions.SAFE_METHODS:
            return True
        
        # Check if user is the owner (for objects that have an owner/user field)
        if hasattr(obj, 'user') and obj.user == request.user:
            return True
            
        # Check if user is staff/admin
        return request.user.is_staff or request.user.role in ['staff', 'admin']