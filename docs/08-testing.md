# Testing

## Amaç

- MVP akışlarını güvence altına almak
- Regression riskini azaltmak

## Backend (Django/DRF) Zorunlu Testler

- Test runner: Django built-in (manage.py test)
- Rating upsert:
  - aynı user aynı recipe için ikinci puanda update olmalı (yeni kayıt değil)
  - score 1..10 validation
- Recipe create:
  - auth required
  - ingredient_ids geçerli olmalı
- Recipe list filter:
  - ingredient_ids ile filtre doğru çalışmalı
- Permissions:
  - create/rate -> 401
  - list/detail -> public

## iOS Zorunlu Testler

- ViewModel unit test:
  - loading -> success state
  - loading -> error state
- AuthSession:
  - token var/yok durumunda auth state doğru
- API client decode:
  - recipe list response decode ediliyor

## Test Kuralı

- Yeni feature -> en az 1 unit test veya 1 API test eklenmeden “done” sayılmaz.
