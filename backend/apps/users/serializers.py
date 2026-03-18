"""
User serializers.
"""
from rest_framework import serializers
from apps.users.models import User


class UserSerializer(serializers.ModelSerializer):
    """Serializer for user data."""
    
    class Meta:
        model = User
        fields = ('id', 'email', 'name', 'provider', 'created_at')
        read_only_fields = ('id', 'created_at')


class AuthResponseSerializer(serializers.Serializer):
    """Serializer for auth response with tokens."""
    access_token = serializers.CharField()
    refresh_token = serializers.CharField()
    user = UserSerializer()


class GoogleAuthSerializer(serializers.Serializer):
    """Serializer for Google authentication."""
    id_token = serializers.CharField()


class FacebookAuthSerializer(serializers.Serializer):
    """Serializer for Facebook authentication."""
    access_token = serializers.CharField()


class RefreshTokenSerializer(serializers.Serializer):
    """Serializer for token refresh."""
    refresh_token = serializers.CharField()
