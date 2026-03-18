"""
Social authentication services.
"""
from google.oauth2 import id_token
from google.auth.transport import requests as google_requests
import requests
from django.conf import settings
from rest_framework.exceptions import ValidationError

from apps.users.models import User


class GoogleAuthService:
    """Service for Google OAuth authentication."""
    
    @staticmethod
    def verify_token(token):
        """
        Verify Google ID token and return user info.
        """
        try:
            idinfo = id_token.verify_oauth2_token(
                token,
                google_requests.Request(),
                settings.GOOGLE_CLIENT_ID
            )
            
            if idinfo['iss'] not in ['accounts.google.com', 'https://accounts.google.com']:
                raise ValidationError('Invalid issuer')
            
            return {
                'email': idinfo['email'],
                'name': idinfo.get('name', ''),
                'provider': 'google'
            }
        except Exception as e:
            raise ValidationError(f'Invalid Google token: {str(e)}')
    
    @staticmethod
    def get_or_create_user(user_info):
        """Get or create user from Google auth info."""
        user, created = User.objects.get_or_create(
            email=user_info['email'],
            defaults={
                'name': user_info['name'],
                'provider': 'google'
            }
        )
        return user


class FacebookAuthService:
    """Service for Facebook OAuth authentication."""
    
    @staticmethod
    def verify_token(access_token):
        """
        Verify Facebook access token and return user info.
        """
        try:
            # Verify token with Facebook
            verify_url = f"https://graph.facebook.com/me?access_token={access_token}&fields=id,email,name"
            response = requests.get(verify_url)
            
            if response.status_code != 200:
                raise ValidationError('Invalid Facebook token')
            
            data = response.json()
            
            if 'email' not in data:
                raise ValidationError('Email permission required')
            
            return {
                'email': data['email'],
                'name': data.get('name', ''),
                'provider': 'facebook'
            }
        except requests.RequestException as e:
            raise ValidationError(f'Facebook API error: {str(e)}')
    
    @staticmethod
    def get_or_create_user(user_info):
        """Get or create user from Facebook auth info."""
        user, created = User.objects.get_or_create(
            email=user_info['email'],
            defaults={
                'name': user_info['name'],
                'provider': 'facebook'
            }
        )
        return user
