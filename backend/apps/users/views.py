"""
Authentication views.
"""
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken

from apps.users.serializers import (
    GoogleAuthSerializer,
    FacebookAuthSerializer,
    RefreshTokenSerializer,
    AuthResponseSerializer,
    UserSerializer
)
from apps.users.services import GoogleAuthService, FacebookAuthService
from common.responses import error_response


def get_tokens_for_user(user):
    """Generate JWT tokens for user."""
    refresh = RefreshToken.for_user(user)
    return {
        'access_token': str(refresh.access_token),
        'refresh_token': str(refresh),
    }


@api_view(['POST'])
@permission_classes([AllowAny])
def google_auth(request):
    """
    Authenticate user with Google ID token.
    POST /api/auth/google
    """
    serializer = GoogleAuthSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    # Verify Google token
    user_info = GoogleAuthService.verify_token(serializer.validated_data['id_token'])
    
    # Get or create user
    user = GoogleAuthService.get_or_create_user(user_info)
    
    # Generate tokens
    tokens = get_tokens_for_user(user)
    
    response_data = {
        **tokens,
        'user': UserSerializer(user).data
    }
    
    return Response(response_data, status=status.HTTP_200_OK)


@api_view(['POST'])
@permission_classes([AllowAny])
def facebook_auth(request):
    """
    Authenticate user with Facebook access token.
    POST /api/auth/facebook
    """
    serializer = FacebookAuthSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    # Verify Facebook token
    user_info = FacebookAuthService.verify_token(serializer.validated_data['access_token'])
    
    # Get or create user
    user = FacebookAuthService.get_or_create_user(user_info)
    
    # Generate tokens
    tokens = get_tokens_for_user(user)
    
    response_data = {
        **tokens,
        'user': UserSerializer(user).data
    }
    
    return Response(response_data, status=status.HTTP_200_OK)


@api_view(['POST'])
@permission_classes([AllowAny])
def refresh_token(request):
    """
    Refresh access token using refresh token.
    POST /api/auth/refresh
    """
    serializer = RefreshTokenSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    try:
        refresh = RefreshToken(serializer.validated_data['refresh_token'])
        return Response({
            'access_token': str(refresh.access_token)
        })
    except Exception:
        return error_response(
            'UNAUTHORIZED',
            'Invalid or expired refresh token',
            status.HTTP_401_UNAUTHORIZED
        )


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def logout(request):
    """
    Logout user (client should discard tokens).
    POST /api/auth/logout
    """
    return Response({'ok': True})


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_me(request):
    """
    Get current authenticated user.
    GET /api/me
    """
    serializer = UserSerializer(request.user)
    return Response(serializer.data)
