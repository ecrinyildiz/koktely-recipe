# API Contract (REST/JSON)

## Base

- Base URL: /api
- Content-Type: application/json
- Auth: Bearer JWT (access token)
- Refresh: refresh token ile yeni access alınır

## Auth

### POST /api/auth/google

Request:

- id_token

Response:

- access_token
- refresh_token
- user

### POST /api/auth/facebook

Request:

- access_token (facebook)

Response:

- access_token
- refresh_token
- user

### POST /api/auth/refresh

Request:

- refresh_token

Response:

- access_token

### POST /api/auth/logout

Request:

- refresh_token

Response:

- ok

## Users

### GET /api/me

Auth: required
Response:

- user

### GET /api/users/{user_id}/recipes

Auth: optional
Response:

- recipes (list)

## Ingredients

### GET /api/ingredients

Auth: optional
Response:

- ingredients (list)

## Recipes

### GET /api/recipes

Auth: optional
Query:

- ingredient_ids=1,2,3 (opsiyonel filtre)

Response:

- recipes (list)

### POST /api/recipes

Auth: required
Request:

- title
- instructions
- ingredient_ids (list[int])

Response:

- recipe

### GET /api/recipes/{recipe_id}

Auth: optional
Response:

- recipe
- rating_summary (avg_score, count)

## Ratings

### POST /api/recipes/{recipe_id}/rating

Auth: required
Rules:

- score: 1..10
- user bir tarife sadece 1 puan verir (upsert)

Request:

- score

Response:

- rating
- rating_summary (avg_score, count)

## Response Shapes (minimal)

### user

- id
- name
- email
- provider
- created_at

### ingredient

- id
- name

### recipe

- id
- title
- instructions
- user_id
- created_at
- ingredients (list[ingredient])

### rating

- id
- recipe_id
- user_id
- score
- created_at

## Error Format (tek tip)

Response:

- error: { code, message }

Examples:

- 400 VALIDATION_ERROR
- 401 UNAUTHORIZED
- 403 FORBIDDEN
- 404 NOT_FOUND
