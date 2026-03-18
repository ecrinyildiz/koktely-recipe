"""
Ingredient serializers.
"""
from rest_framework import serializers
from apps.ingredients.models import Ingredient


class IngredientSerializer(serializers.ModelSerializer):
    """Serializer for ingredient data."""
    
    class Meta:
        model = Ingredient
        fields = ('id', 'name')
        read_only_fields = ('id',)
