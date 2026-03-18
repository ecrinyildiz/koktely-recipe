"""
Rating model for recipe ratings.
"""
from django.db import models
from django.conf import settings
from django.core.validators import MinValueValidator, MaxValueValidator
from apps.recipes.models import Recipe


class Rating(models.Model):
    """
    User rating for a recipe (1-10).
    One rating per user per recipe (unique constraint).
    """
    recipe = models.ForeignKey(
        Recipe,
        on_delete=models.CASCADE,
        related_name='ratings'
    )
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='ratings'
    )
    score = models.IntegerField(
        validators=[MinValueValidator(1), MaxValueValidator(10)]
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'ratings'
        unique_together = ('recipe', 'user')
        indexes = [
            models.Index(fields=['recipe', 'user']),
        ]
    
    def __str__(self):
        return f"{self.user.email} rated {self.recipe.title}: {self.score}/10"
