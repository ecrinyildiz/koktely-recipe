# Kokteyl Recipe - AI Coding Agent Instructions

## Project Overview

iOS cocktail recipe app with Django REST backend. Users create recipes, browse public listings, rate recipes (1-10), and filter by ingredients. MVP focuses on essential features only.

**Critical**: Read `docs/` before any implementation. All requirements, data models, API contracts, and guidelines are documented there.

## Architecture & Boundaries

### Backend (Django/DRF)

- **Location**: `backend/`
- **Structure**: `config/`, `apps/users`, `apps/recipes`, `apps/ingredients`, `apps/ratings`, `common/`
- **Auth**: JWT (access + refresh tokens). Social login via Google/Facebook
- **Data Model** (see `docs/03-data-model.md`):
  - User (id, email, name, provider)
  - Recipe (id, title, instructions, user_id) with many-to-many Ingredients
  - Rating (recipe_id, user_id, score) - **unique constraint per user+recipe**

### iOS (SwiftUI/MVVM)

- **Location**: `ios/`
- **Structure**: `App/`, `Features/{Auth,Recipes,Profile,Ingredients}`, `Core/{Networking,Auth,Models,Utils}`, `Resources/`
- **Pattern**: MVVM - View (UI only) → ViewModel (ObservableObject, state) → Service (network) → URLSession
- **Auth**: Tokens stored in Keychain. `AuthSession` as app-level `@EnvironmentObject`
- **Min iOS**: 16

## Critical Workflows

### Adding Features

1. **Check scope**: Feature must exist in `docs/02-requirements.md`. Don't add out-of-scope features
2. **Verify contract**: API changes require updating `docs/04-api-contract.md`
3. **Follow patterns**: Backend uses Service + Repository layers; iOS uses ViewModel + Service + Client

### Backend Development

```bash
# Setup (when implementing)
cd backend
python manage.py migrate
python manage.py test

# Query efficiency is mandatory
Recipe.objects.select_related('user').prefetch_related('ingredients', 'ratings')
```

### iOS Development

```swift
// Always follow MVVM separation:
// - View: SwiftUI, @StateObject for VM
// - ViewModel: @Published state, calls service
// - Service: URLSession, Codable, returns Result<T, Error>

// Token refresh on 401: implement once in APIClient, retry original request
```

### Testing Requirements

- **Backend**: Rating upsert (no duplicates), ingredient filter, permission checks. Run `python manage.py test`
- **iOS**: ViewModel state transitions (loading→success, loading→error), decode tests
- **Rule**: No feature is "done" without at least 1 test

## Project-Specific Conventions

### Scope Boundaries (STRICT)

- **No**: quantity/units on ingredients, comments, favorites, video content, offline mode
- **Yes**: Title, instructions (free text), ingredient list, 1-10 ratings, ingredient-based filtering

### Data Integrity Rules

1. Rating: One per user+recipe (upsert pattern, not insert). Score validation: 1-10
2. Ingredients: Predefined list (admin-managed), not user-created
3. Permissions: Recipe create/rate requires auth; list/detail are public

### API Response Patterns

- Standard error: `{"error": {"code": "...", "message": "..."}}`
- Rating summary: Computed fields `avg_score` and `count` on recipe endpoints (use `annotate()`)
- Ingredient filtering: `GET /api/recipes?ingredient_ids=1,2,3` returns recipes containing ANY of those ingredients

### Performance Requirements

- **Backend**: No N+1 queries. Always use `select_related`/`prefetch_related` on lists
- **iOS**: Lists must be fast. Show loading states. Handle errors gracefully
- **Filtering**: Must remain fast even with 100+ recipes

## Integration Points

### Auth Flow

1. iOS sends Google/Facebook token → `POST /api/auth/{google|facebook}`
2. Backend validates social token, returns JWT access + refresh
3. iOS stores both in Keychain, updates `AuthSession.isAuthenticated`
4. On 401, iOS calls `POST /api/auth/refresh` once, retries original request
5. If refresh fails → logout user

### Recipe Creation

1. User must be authenticated
2. Frontend sends: `{title, instructions, ingredient_ids: [1,2,3]}`
3. Backend validates ingredient IDs exist, creates Recipe + RecipeIngredient links
4. Response includes created recipe with nested ingredients

### Rating System

1. User rates 1-10 via `POST /api/recipes/{id}/rate` with `{score: 5}`
2. Backend upserts (updates if exists): `Rating.objects.update_or_create(user=..., recipe=...)`
3. Recipe list shows `avg_score` and `rating_count` (computed via aggregation)

## Key Files Reference

- **Requirements**: `docs/02-requirements.md` - Feature scope (what exists, what doesn't)
- **Data Model**: `docs/03-data-model.md` - Database schema (5 tables, no more)
- **API Contract**: `docs/04-api-contract.md` - All endpoints, request/response shapes
- **Backend Guide**: `docs/06-backend-guidelines.md` - Django patterns, query optimization
- **iOS Guide**: `docs/05-ios-guidelines.md` - MVVM structure, token handling
- **Testing**: `docs/08-testing.md` - Mandatory test coverage

## Before You Code

1. **Read** `docs/02-requirements.md` and `docs/03-data-model.md`
2. **Verify** feature is in scope (don't invent features)
3. **Check** if existing model can be extended vs adding new tables (prefer extension)
4. **Plan** with SOLID: separate concerns (view/vm/service on iOS, viewset/service/repository on backend)
5. **Test**: Write at least 1 test for any new endpoint or screen
