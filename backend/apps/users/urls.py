"""
User app URLs.
"""
from django.urls import path
from apps.users import views

urlpatterns = [
    path('google', views.google_auth, name='google-auth'),
    path('facebook', views.facebook_auth, name='facebook-auth'),
    path('refresh', views.refresh_token, name='refresh-token'),
    path('logout', views.logout, name='logout'),
    path('me', views.get_me, name='get-me'),
]
