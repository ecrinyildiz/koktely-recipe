"""
Ingredient views.
"""
from rest_framework import viewsets
from rest_framework.permissions import AllowAny
from apps.ingredients.models import Ingredient
from apps.ingredients.serializers import IngredientSerializer


class IngredientViewSet(viewsets.ReadOnlyModelViewSet):
    """
    ViewSet for listing ingredients.
    GET /api/ingredients
    """
    queryset = Ingredient.objects.all()
    serializer_class = IngredientSerializer
    permission_classes = [AllowAny]
    pagination_class = None  # No pagination for ingredient list
