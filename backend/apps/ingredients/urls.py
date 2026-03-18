"""
Ingredient app URLs.
"""
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from apps.ingredients import views

router = DefaultRouter()
router.register('', views.IngredientViewSet, basename='ingredient')

urlpatterns = [
    path('', include(router.urls)),
]
