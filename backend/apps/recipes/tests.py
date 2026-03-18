"""
Tests for Recipe API.
"""
from django.test import TestCase
from rest_framework.test import APIClient
from rest_framework import status
from apps.users.models import User
from apps.recipes.models import Recipe
from apps.ingredients.models import Ingredient


class RecipeAPITest(TestCase):
    """Test Recipe API endpoints."""
    
    def setUp(self):
        """Set up test data."""
        self.client = APIClient()
        self.user = User.objects.create_user(
            email='test@example.com',
            name='Test User'
        )
        self.ingredient1 = Ingredient.objects.create(name='Vodka')
        self.ingredient2 = Ingredient.objects.create(name='Lime')
        self.ingredient3 = Ingredient.objects.create(name='Rum')
    
    def test_create_recipe_authenticated(self):
        """Test creating recipe when authenticated."""
        self.client.force_authenticate(user=self.user)
        
        data = {
            'title': 'Test Cocktail',
            'instructions': 'Mix well',
            'ingredient_ids': [self.ingredient1.id, self.ingredient2.id]
        }
        
        response = self.client.post('/api/recipes/', data, format='json')
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(Recipe.objects.count(), 1)
        
        recipe = Recipe.objects.first()
        self.assertEqual(recipe.title, 'Test Cocktail')
        self.assertEqual(recipe.user, self.user)
        self.assertEqual(recipe.ingredients.count(), 2)
    
    def test_create_recipe_unauthenticated(self):
        """Test creating recipe without authentication."""
        data = {
            'title': 'Test Cocktail',
            'instructions': 'Mix well',
            'ingredient_ids': [self.ingredient1.id]
        }
        
        response = self.client.post('/api/recipes/', data, format='json')
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)
    
    def test_list_recipes_public(self):
        """Test listing recipes without authentication."""
        # Create test recipes
        recipe1 = Recipe.objects.create(
            title='Cocktail 1',
            instructions='Instructions 1',
            user=self.user
        )
        recipe1.ingredients.add(self.ingredient1)
        
        response = self.client.get('/api/recipes/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data['results']), 1)
    
    def test_filter_by_ingredients(self):
        """Test filtering recipes by ingredient IDs."""
        # Create recipes with different ingredients
        recipe1 = Recipe.objects.create(
            title='Vodka Cocktail',
            instructions='Instructions 1',
            user=self.user
        )
        recipe1.ingredients.add(self.ingredient1)  # Vodka
        
        recipe2 = Recipe.objects.create(
            title='Rum Cocktail',
            instructions='Instructions 2',
            user=self.user
        )
        recipe2.ingredients.add(self.ingredient3)  # Rum
        
        # Filter by Vodka
        response = self.client.get(f'/api/recipes/?ingredient_ids={self.ingredient1.id}')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data['results']), 1)
        self.assertEqual(response.data['results'][0]['title'], 'Vodka Cocktail')
        
        # Filter by multiple ingredients
        response = self.client.get(f'/api/recipes/?ingredient_ids={self.ingredient1.id},{self.ingredient3.id}')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data['results']), 2)
