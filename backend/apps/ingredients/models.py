"""
Ingredient model - predefined list managed by admin.
"""
from django.db import models


class Ingredient(models.Model):
    """
    Predefined ingredient list.
    Not user-created - admin only.
    """
    name = models.CharField(max_length=100, unique=True, db_index=True)
    
    class Meta:
        db_table = 'ingredients'
        ordering = ['name']
    
    def __str__(self):
        return self.name
