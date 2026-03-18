"""
Recipe app URLs.
"""
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from apps.recipes import views
from apps.users.views import get_me

router = DefaultRouter()
router.register('', views.RecipeViewSet, basename='recipe')

urlpatterns = [
    # User recipes endpoint
    path('users/<int:user_id>/recipes/', views.RecipeViewSet.as_view({'get': 'list'}), name='user-recipes'),
    path('', include(router.urls)),
]
