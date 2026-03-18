# Kokteyl Recipe - Backend

Django REST Framework backend for the Kokteyl Recipe iOS app.

## Setup

### Prerequisites

- Python 3.10+
- PostgreSQL 14+
- pip and virtualenv

### Installation

1. Create virtual environment:

```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. Install dependencies:

```bash
pip install -r requirements.txt
```

3. Setup environment variables:

```bash
cp .env.example .env
# Edit .env with your settings
```

4. Setup database:

```bash
# Create PostgreSQL database
createdb kokteyl_recipe

# Run migrations
python manage.py migrate
```

5. Create superuser:

```bash
python manage.py createsuperuser
```

6. Run development server:

```bash
python manage.py runserver
```

API will be available at `http://localhost:8000/api/`

## Project Structure

```
backend/
├── config/              # Django settings and URL config
├── apps/
│   ├── users/          # User model and authentication
│   ├── recipes/        # Recipe CRUD and endpoints
│   ├── ingredients/    # Ingredient list
│   └── ratings/        # Recipe rating system
├── common/             # Shared utilities
│   ├── exceptions.py   # Custom exception handler
│   └── responses.py    # Standard response helpers
└── manage.py
```

## API Endpoints

See `docs/04-api-contract.md` for full API documentation.

### Authentication

- `POST /api/auth/google` - Google OAuth login
- `POST /api/auth/facebook` - Facebook OAuth login
- `POST /api/auth/refresh` - Refresh access token
- `POST /api/auth/logout` - Logout
- `GET /api/auth/me` - Get current user

### Recipes

- `GET /api/recipes/` - List recipes (with optional `?ingredient_ids=1,2,3` filter)
- `POST /api/recipes/` - Create recipe (auth required)
- `GET /api/recipes/{id}/` - Get recipe detail
- `POST /api/recipes/{id}/rate` - Rate recipe 1-10 (auth required)

### Ingredients

- `GET /api/ingredients/` - List all ingredients

### Users

- `GET /api/users/{user_id}/recipes/` - Get user's recipes

## Testing

Run tests:

```bash
python manage.py test
```

Run specific app tests:

```bash
python manage.py test apps.ratings
python manage.py test apps.recipes
```

## Key Implementation Notes

### Rating Upsert Pattern

Ratings use `update_or_create` to ensure one rating per user per recipe:

```python
rating, created = Rating.objects.update_or_create(
    recipe=recipe,
    user=request.user,
    defaults={'score': score}
)
```

### Query Optimization

Recipe list uses `select_related` and `prefetch_related` to avoid N+1:

```python
Recipe.objects.select_related('user').prefetch_related('ingredients').annotate(
    avg_score=Avg('ratings__score'),
    rating_count=Count('ratings')
)
```

### Ingredient Filtering

Filter recipes by ANY of the specified ingredients:

```python
queryset.filter(ingredients__id__in=ids).distinct()
```

## Admin Panel

Access at `http://localhost:8000/admin/` after creating superuser.

Add initial ingredients through admin panel before testing recipe creation.

## Development Guidelines

See project documentation:

- `docs/02-requirements.md` - Feature requirements
- `docs/03-data-model.md` - Database schema
- `docs/06-backend-guidelines.md` - Django/DRF patterns
- `docs/08-testing.md` - Testing requirements
