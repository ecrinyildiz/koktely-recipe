"""
API URL Configuration
"""
from django.urls import path, include

urlpatterns = [
    path('auth/', include('apps.users.urls')),
    path('ingredients/', include('apps.ingredients.urls')),
    path('recipes/', include('apps.recipes.urls')),
]
