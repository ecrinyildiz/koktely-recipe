"""
Recipe views.
"""
from django.db.models import Avg, Count, Q
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticatedOrReadOnly, IsAuthenticated
from rest_framework.response import Response

from apps.recipes.models import Recipe
from apps.recipes.serializers import (
    RecipeListSerializer,
    RecipeDetailSerializer,
    RecipeCreateSerializer
)
from apps.ratings.models import Rating
from common.responses import error_response


class RecipeViewSet(viewsets.ModelViewSet):
    """
    ViewSet for recipe CRUD operations.
    """
    permission_classes = [IsAuthenticatedOrReadOnly]
    
    def get_queryset(self):
        """
        Get queryset with optimized queries.
        Filter by ingredient_ids if provided.
        """
        queryset = Recipe.objects.select_related('user').prefetch_related('ingredients')
        
        # Annotate with rating summary for list view
        queryset = queryset.annotate(
            avg_score=Avg('ratings__score'),
            rating_count=Count('ratings')
        )
        
        # Filter by ingredient_ids if provided
        ingredient_ids = self.request.query_params.get('ingredient_ids')
        if ingredient_ids:
            try:
                ids = [int(id.strip()) for id in ingredient_ids.split(',')]
                # Filter recipes that have ANY of the specified ingredients
                queryset = queryset.filter(ingredients__id__in=ids).distinct()
            except ValueError:
                pass  # Ignore invalid ingredient_ids
        
        return queryset
    
    def get_serializer_class(self):
        """Return appropriate serializer based on action."""
        if self.action == 'create':
            return RecipeCreateSerializer
        elif self.action == 'retrieve':
            return RecipeDetailSerializer
        return RecipeListSerializer
    
    def perform_create(self, serializer):
        """Set user when creating recipe."""
        serializer.save(user=self.request.user)
    
    @action(detail=True, methods=['post'], permission_classes=[IsAuthenticated])
    def rate(self, request, pk=None):
        """
        Rate a recipe (1-10).
        POST /api/recipes/{id}/rate
        """
        recipe = self.get_object()
        score = request.data.get('score')
        
        # Validate score
        if not score:
            return error_response('VALIDATION_ERROR', 'Score is required', status.HTTP_400_BAD_REQUEST)
        
        try:
            score = int(score)
            if score < 1 or score > 10:
                raise ValueError
        except (ValueError, TypeError):
            return error_response('VALIDATION_ERROR', 'Score must be between 1 and 10', status.HTTP_400_BAD_REQUEST)
        
        # Upsert rating (update if exists, create if not)
        rating, created = Rating.objects.update_or_create(
            recipe=recipe,
            user=request.user,
            defaults={'score': score}
        )
        
        return Response({
            'score': rating.score,
            'created': created
        }, status=status.HTTP_200_OK)
