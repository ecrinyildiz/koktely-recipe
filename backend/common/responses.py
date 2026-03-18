"""
Standard response helpers.
"""
from rest_framework.response import Response
from rest_framework import status


def success_response(data, status_code=status.HTTP_200_OK):
    """Return a successful response."""
    return Response(data, status=status_code)


def error_response(code, message, status_code=status.HTTP_400_BAD_REQUEST):
    """Return an error response."""
    return Response(
        {
            'error': {
                'code': code,
                'message': message
            }
        },
        status=status_code
    )
