# Kokteyl Recipe

iOS cocktail recipe app with Django REST backend. Users create recipes, browse public listings, rate recipes (1-10), and filter by ingredients.

## Project Structure

```
kokteyl-recipe/
├── docs/                          # Complete project documentation
│   ├── 00-vision.md              # Project vision and goals
│   ├── 01-roadmap.md             # Development roadmap
│   ├── 02-requirements.md        # Feature requirements
│   ├── 03-data-model.md          # Database schema
│   ├── 04-api-contract.md        # API endpoints specification
│   ├── 05-ios-guidelines.md      # iOS development patterns
│   ├── 06-backend-guidelines.md  # Django development patterns
│   ├── 07-copilot-prompts.md     # AI coding guidelines
│   └── 08-testing.md             # Testing requirements
├── backend/                       # Django REST API
│   ├── apps/                     # Django apps
│   │   ├── users/               # Authentication & users
│   │   ├── recipes/             # Recipe CRUD
│   │   ├── ingredients/         # Ingredient list
│   │   └── ratings/             # Rating system
│   ├── config/                   # Django settings
│   ├── common/                   # Shared utilities
│   └── requirements.txt
└── ios/                          # iOS SwiftUI app
    └── KokteylRecipe/
        ├── App/                  # App entry point
        ├── Core/                 # Core functionality
        │   ├── Networking/      # API client
        │   ├── Auth/            # Auth & token management
        │   └── Models/          # Data models
        └── Features/             # Feature modules (MVVM)
            ├── Auth/            # Login
            ├── Recipes/         # Recipe screens
            └── Profile/         # User profile
```

## Quick Start

### Backend Setup

1. **Prerequisites**: Python 3.10+, PostgreSQL 14+

2. **Install and run**:

```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Setup database
cp .env.example .env
# Edit .env with your PostgreSQL credentials

# Run migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Run server
python manage.py runserver
```

3. **Add initial ingredients** via admin panel at `http://localhost:8000/admin/`

4. **Run tests**:

```bash
python manage.py test
```

### iOS Setup

The iOS project structure is ready with:

- Complete MVVM architecture
- API client with automatic token refresh
- Keychain-based token storage
- SwiftUI views for recipes, profile, and auth

**Note**: This requires Xcode to build. The Swift files are provided as a starter template. You'll need to:

1. Create an Xcode project
2. Add the provided Swift files
3. Configure social auth (Google/Facebook)
4. Update API base URL in `APIClient.swift`

See `ios/README.md` for complete setup instructions.

## Key Features

### MVP Scope ✅

- ✅ User authentication (Google, Facebook)
- ✅ JWT token management with refresh
- ✅ Recipe CRUD operations
- ✅ Recipe listing (public)
- ✅ Recipe detail with ratings
- ✅ Rating system (1-10, one per user per recipe)
- ✅ Ingredient filtering
- ✅ User profile with their recipes

### Out of Scope ❌

- ❌ Quantity/units on ingredients
- ❌ Comments on recipes
- ❌ Favorites/bookmarks
- ❌ Video content
- ❌ Offline mode
- ❌ E-commerce

## Architecture

### Backend (Django/DRF)

- **Pattern**: Service + Repository layers
- **Auth**: JWT with social login (Google, Facebook)
- **Database**: PostgreSQL with optimized queries
- **API**: RESTful JSON endpoints with standard error responses

### iOS (SwiftUI)

- **Pattern**: MVVM (View → ViewModel → Service → APIClient)
- **State**: ObservableObject with @Published properties
- **Auth**: Keychain storage, automatic token refresh on 401
- **Networking**: URLSession with Result types

## Data Model

Five tables total:

- **User**: id, email, name, provider, created_at
- **Recipe**: id, title, instructions, user_id, created_at
- **Ingredient**: id, name (admin-managed)
- **RecipeIngredient**: recipe_id, ingredient_id (many-to-many)
- **Rating**: id, recipe_id, user_id, score (1-10), unique(recipe_id, user_id)

## API Endpoints

### Authentication

- `POST /api/auth/google` - Google OAuth login
- `POST /api/auth/facebook` - Facebook OAuth login
- `POST /api/auth/refresh` - Refresh access token
- `POST /api/auth/logout` - Logout
- `GET /api/auth/me` - Get current user

### Recipes

- `GET /api/recipes/` - List recipes (optional filter: `?ingredient_ids=1,2,3`)
- `POST /api/recipes/` - Create recipe (auth required)
- `GET /api/recipes/{id}/` - Get recipe detail
- `POST /api/recipes/{id}/rate` - Rate recipe 1-10 (auth required)

### Ingredients

- `GET /api/ingredients/` - List all ingredients

### Users

- `GET /api/users/{user_id}/recipes/` - Get user's recipes

See `docs/04-api-contract.md` for complete API specification.

## Development Guidelines

### Before You Code

1. Read `docs/02-requirements.md` and `docs/03-data-model.md`
2. Verify feature is in scope (don't add features not in requirements)
3. Check if existing model can be extended vs adding new tables
4. Follow SOLID principles (separate concerns)
5. Write at least 1 test for new features

### Backend Rules

- No N+1 queries: always use `select_related`/`prefetch_related`
- Rating upsert: use `update_or_create` (one rating per user per recipe)
- Ingredient filtering: recipes with ANY of specified ingredients
- Standard error format: `{"error": {"code": "...", "message": "..."}}`

### iOS Rules

- MVVM separation: View (UI) → ViewModel (state) → Service (network)
- Token refresh: automatic retry on 401 (once)
- State management: `@StateObject` for creation, `@ObservedObject` for injection
- Auth: `AuthSession` as `@EnvironmentObject`

## Testing

### Backend

```bash
cd backend
python manage.py test

# Specific app
python manage.py test apps.ratings
python manage.py test apps.recipes
```

Required tests:

- Rating upsert (no duplicates)
- Ingredient filtering
- Permission checks
- Score validation (1-10)

### iOS

Run tests in Xcode (Cmd+U):

- ViewModel state transitions
- API response decoding
- Auth flow

## Documentation

All project documentation is in `docs/`:

- Architecture decisions
- API contracts
- Development patterns
- Testing requirements
- AI coding guidelines

## Contributing

1. Check `docs/02-requirements.md` for feature scope
2. Follow patterns in `docs/05-ios-guidelines.md` or `docs/06-backend-guidelines.md`
3. Write tests per `docs/08-testing.md`
4. No feature is "done" without at least 1 test

## License

[Your License Here]

## Next Steps

1. **Backend**: Run migrations, create superuser, add ingredients via admin
2. **iOS**: Setup Xcode project, configure social auth, update API base URL
3. **Testing**: Run backend tests, add iOS unit tests
4. **Deployment**: Configure production database, deploy backend, submit iOS app

---

**Note**: This project follows strict MVP scope. All features are documented in `docs/`. For AI agents: read `.github/copilot-instructions.md` for development guidelines.
