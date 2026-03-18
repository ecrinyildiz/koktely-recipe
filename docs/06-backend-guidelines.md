# Backend Guidelines (Django)

## Stack

- Language: Python
- Framework: Django
- API: Django REST Framework (DRF)
- Auth: JWT (access + refresh)
- Social Login: Google, Facebook
- Database: PostgreSQL
- ORM: Django ORM

## Proje Yapısı

backend/

- config/ (settings, urls, wsgi/asgi)
- apps/
  - users/
  - recipes/
  - ingredients/
  - ratings/
- common/
  - auth/ (JWT, permissions)
  - responses/ (standard response helpers)
  - exceptions/ (custom errors)
- manage.py

## App Sorumlulukları

- users:
  - social login
  - user profile
- recipes:
  - recipe CRUD
  - recipe list / detail
- ingredients:
  - predefined ingredient list
- ratings:
  - rate recipe (1–10)
  - rating summary

## API Kuralları

- REST only
- JSON only
- Versioning: /api
- HTTP status code’lar doğru kullanılmalı
- Pagination (list endpoint’leri için)

## Auth Kuralları

- Access token: kısa ömürlü
- Refresh token: uzun ömürlü
- Authorization header:
  - Authorization: Bearer <access_token>
- Refresh başarısızsa: 401

## Permissions

- Tarif oluşturma: authenticated
- Tarif puanlama: authenticated
- Tarif görüntüleme: public
- Profil görüntüleme: public
- Kendi tariflerini görme: authenticated

## Serializer Kuralları

- Request ve Response açıkça ayrılır
- Nested serializer yalnızca gerekli alanlar için
- Rating summary (avg_score, count) computed field

## Business Rules

- Bir kullanıcı bir tarife yalnızca 1 puan verebilir
- Rating score: 1–10
- Ingredient listesi ön tanımlıdır
- Tarif instructions alanı serbest metindir

## Error Standardı

Response formatı:

- { "error": { "code": "...", "message": "..." } }

Zorunlu error code’lar:

- VALIDATION_ERROR
- UNAUTHORIZED
- FORBIDDEN
- NOT_FOUND

## Performans

- Recipe list endpoint’lerinde:
  - select_related / prefetch_related
- Filtreleme:
  - ingredient_ids query param
- Index:
  - recipe_id
  - user_id

## Migration Kuralları

- Her model değişikliğinde migration
- Migration dosyaları silinmez

## Test (MVP seviyesi)

- Test runner: Django built-in (manage.py test)
- Her app kendi tests.py veya tests/ paketi altında testlerini tutar
- MVP akışları için zorunlu testler docs/08-testing.md
