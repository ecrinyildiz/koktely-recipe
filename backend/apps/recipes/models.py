"""
Recipe models.
"""
from django.db import models
from django.conf import settings
from apps.ingredients.models import Ingredient


class Recipe(models.Model):
    """
    Cocktail recipe with title, instructions, and ingredients.
    """
    title = models.CharField(max_length=255, db_index=True)
    instructions = models.TextField()
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='recipes'
    )
    ingredients = models.ManyToManyField(
        Ingredient,
        through='RecipeIngredient',
        related_name='recipes'
    )
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'recipes'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['-created_at']),
            models.Index(fields=['user', '-created_at']),
        ]
    
    def __str__(self):
        return self.title


class RecipeIngredient(models.Model):
    """
    Many-to-many relationship between Recipe and Ingredient.
    """
    recipe = models.ForeignKey(Recipe, on_delete=models.CASCADE)
    ingredient = models.ForeignKey(Ingredient, on_delete=models.CASCADE)
    
    class Meta:
        db_table = 'recipe_ingredients'
        unique_together = ('recipe', 'ingredient')
    
    def __str__(self):
        return f"{self.recipe.title} - {self.ingredient.name}"
