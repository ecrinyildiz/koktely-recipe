"""
Tests for Rating model and upsert behavior.
"""
from django.test import TestCase
from apps.users.models import User
from apps.recipes.models import Recipe
from apps.ingredients.models import Ingredient
from apps.ratings.models import Rating


class RatingModelTest(TestCase):
    """Test Rating model."""
    
    def setUp(self):
        """Set up test data."""
        self.user = User.objects.create_user(
            email='test@example.com',
            name='Test User'
        )
        self.ingredient = Ingredient.objects.create(name='Vodka')
        self.recipe = Recipe.objects.create(
            title='Test Recipe',
            instructions='Test instructions',
            user=self.user
        )
        self.recipe.ingredients.add(self.ingredient)
    
    def test_create_rating(self):
        """Test creating a rating."""
        rating = Rating.objects.create(
            recipe=self.recipe,
            user=self.user,
            score=8
        )
        self.assertEqual(rating.score, 8)
        self.assertEqual(rating.recipe, self.recipe)
        self.assertEqual(rating.user, self.user)
    
    def test_rating_upsert(self):
        """Test that rating is updated, not duplicated."""
        # Create first rating
        Rating.objects.create(
            recipe=self.recipe,
            user=self.user,
            score=7
        )
        self.assertEqual(Rating.objects.count(), 1)
        
        # Update rating using update_or_create
        rating, created = Rating.objects.update_or_create(
            recipe=self.recipe,
            user=self.user,
            defaults={'score': 9}
        )
        
        self.assertFalse(created)
        self.assertEqual(rating.score, 9)
        self.assertEqual(Rating.objects.count(), 1)  # Still only 1 rating
    
    def test_unique_constraint(self):
        """Test unique constraint on recipe + user."""
        Rating.objects.create(
            recipe=self.recipe,
            user=self.user,
            score=7
        )
        
        # Try to create duplicate
        with self.assertRaises(Exception):
            Rating.objects.create(
                recipe=self.recipe,
                user=self.user,
                score=8
            )
    
    def test_score_validation(self):
        """Test score validation (1-10)."""
        # Valid score
        rating = Rating.objects.create(
            recipe=self.recipe,
            user=self.user,
            score=5
        )
        rating.full_clean()  # Should not raise
        
        # Invalid score < 1
        invalid_rating = Rating(
            recipe=self.recipe,
            user=User.objects.create_user(email='test2@example.com', name='Test2'),
            score=0
        )
        with self.assertRaises(Exception):
            invalid_rating.full_clean()
        
        # Invalid score > 10
        invalid_rating = Rating(
            recipe=self.recipe,
            user=User.objects.create_user(email='test3@example.com', name='Test3'),
            score=11
        )
        with self.assertRaises(Exception):
            invalid_rating.full_clean()
