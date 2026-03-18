"""
Recipe serializers.
"""
from rest_framework import serializers
from django.db.models import Avg, Count
from apps.recipes.models import Recipe, RecipeIngredient
from apps.ingredients.serializers import IngredientSerializer
from apps.users.serializers import UserSerializer


class RecipeIngredientSerializer(serializers.ModelSerializer):
    """Serializer for recipe ingredients."""
    id = serializers.IntegerField(source='ingredient.id', read_only=True)
    name = serializers.CharField(source='ingredient.name', read_only=True)
    
    class Meta:
        model = RecipeIngredient
        fields = ('id', 'name')


class RecipeListSerializer(serializers.ModelSerializer):
    """Serializer for recipe list with rating summary."""
    user = UserSerializer(read_only=True)
    ingredients = IngredientSerializer(many=True, read_only=True)
    avg_score = serializers.SerializerMethodField()
    rating_count = serializers.SerializerMethodField()
    
    class Meta:
        model = Recipe
        fields = (
            'id', 'title', 'instructions', 'user', 
            'ingredients', 'created_at',
            'avg_score', 'rating_count'
        )
        read_only_fields = ('id', 'created_at')
    
    def get_avg_score(self, obj):
        """Get average rating score."""
        if hasattr(obj, 'avg_score'):
            return round(obj.avg_score, 1) if obj.avg_score else None
        return None
    
    def get_rating_count(self, obj):
        """Get total rating count."""
        if hasattr(obj, 'rating_count'):
            return obj.rating_count or 0
        return 0


class RecipeDetailSerializer(serializers.ModelSerializer):
    """Serializer for recipe detail."""
    user = UserSerializer(read_only=True)
    ingredients = IngredientSerializer(many=True, read_only=True)
    avg_score = serializers.SerializerMethodField()
    rating_count = serializers.SerializerMethodField()
    
    class Meta:
        model = Recipe
        fields = (
            'id', 'title', 'instructions', 'user', 
            'ingredients', 'created_at',
            'avg_score', 'rating_count'
        )
        read_only_fields = ('id', 'created_at')
    
    def get_avg_score(self, obj):
        """Get average rating score."""
        avg = obj.ratings.aggregate(avg=Avg('score'))['avg']
        return round(avg, 1) if avg else None
    
    def get_rating_count(self, obj):
        """Get total rating count."""
        return obj.ratings.count()


class RecipeCreateSerializer(serializers.ModelSerializer):
    """Serializer for recipe creation."""
    ingredient_ids = serializers.ListField(
        child=serializers.IntegerField(),
        write_only=True
    )
    ingredients = IngredientSerializer(many=True, read_only=True)
    user = UserSerializer(read_only=True)
    
    class Meta:
        model = Recipe
        fields = ('id', 'title', 'instructions', 'ingredient_ids', 'ingredients', 'user', 'created_at')
        read_only_fields = ('id', 'created_at')
    
    def validate_ingredient_ids(self, value):
        """Validate that all ingredient IDs exist."""
        from apps.ingredients.models import Ingredient
        
        if not value:
            raise serializers.ValidationError("At least one ingredient is required.")
        
        existing_ids = set(Ingredient.objects.filter(id__in=value).values_list('id', flat=True))
        invalid_ids = set(value) - existing_ids
        
        if invalid_ids:
            raise serializers.ValidationError(f"Invalid ingredient IDs: {invalid_ids}")
        
        return value
    
    def create(self, validated_data):
        """Create recipe with ingredients."""
        ingredient_ids = validated_data.pop('ingredient_ids')
        recipe = Recipe.objects.create(**validated_data)
        
        # Create recipe ingredients
        RecipeIngredient.objects.bulk_create([
            RecipeIngredient(recipe=recipe, ingredient_id=ing_id)
            for ing_id in ingredient_ids
        ])
        
        return recipe
