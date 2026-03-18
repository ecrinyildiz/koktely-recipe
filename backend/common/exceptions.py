"""
Custom exception handler for consistent error responses.
"""
from rest_framework.views import exception_handler as drf_exception_handler
from rest_framework.response import Response
from rest_framework import status


def custom_exception_handler(exc, context):
    """
    Custom exception handler that returns standardized error responses.
    Format: {"error": {"code": "...", "message": "..."}}
    """
    response = drf_exception_handler(exc, context)
    
    if response is not None:
        error_code = get_error_code(exc)
        error_message = get_error_message(response.data)
        
        response.data = {
            'error': {
                'code': error_code,
                'message': error_message
            }
        }
    
    return response


def get_error_code(exc):
    """Map exception to error code."""
    from rest_framework.exceptions import (
        ValidationError,
        AuthenticationFailed,
        NotAuthenticated,
        PermissionDenied,
        NotFound
    )
    
    if isinstance(exc, ValidationError):
        return 'VALIDATION_ERROR'
    elif isinstance(exc, (AuthenticationFailed, NotAuthenticated)):
        return 'UNAUTHORIZED'
    elif isinstance(exc, PermissionDenied):
        return 'FORBIDDEN'
    elif isinstance(exc, NotFound):
        return 'NOT_FOUND'
    else:
        return 'ERROR'


def get_error_message(data):
    """Extract error message from response data."""
    if isinstance(data, dict):
        if 'detail' in data:
            return str(data['detail'])
        # Return first error message from validation errors
        for key, value in data.items():
            if isinstance(value, list) and len(value) > 0:
                return f"{key}: {value[0]}"
            return str(value)
    return str(data)
