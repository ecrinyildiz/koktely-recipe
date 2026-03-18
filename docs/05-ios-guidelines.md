# iOS Guidelines (SwiftUI)

## Target

- Platform: iOS
- Minimum iOS: 16
- UI: SwiftUI
- Pattern: MVVM
- JSON: Codable
- Network: URLSession
- Auth tokens: Keychain

## Klasör Yapısı

ios/

- App/ (App entry, DI, config)
- Features/ (ekran bazlı modüller)
  - Auth/
  - Recipes/
  - Profile/
  - Ingredients/
- Core/
  - Networking/ (API client, endpoints)
  - Auth/ (token store, auth state)
  - Models/ (Codable DTO + domain)
  - Utils/ (helpers)
- Resources/ (assets, strings)

## MVVM Kuralları

- View: sadece UI + event forwarding
- ViewModel:
  - state tutar (loading, error, data)
  - API çağrısını yapar (service üzerinden)
  - view’a hazır veri sağlar
- Service/Client:
  - HTTP çağrıları + decode
  - tek sorumluluk: network
- Model:
  - DTO (API response/request)
  - Domain model (UI’da kullanılan)

## State Yönetimi

- ViewModel: ObservableObject
- State:
  - @StateObject (ViewModel oluşturuluyorsa)
  - @ObservedObject (dışarıdan inject ediliyorsa)
- Basit global auth durumu için:
  - AuthSession (ObservableObject) -> app-level environmentObject

## Networking Standartları

- Tüm istekler JSON
- Base path: /api
- Auth: Authorization: Bearer <access_token>
- Token yenileme:
  - 401 alınırsa 1 kez refresh dene
  - refresh başarılıysa isteği tekrar et
  - refresh başarısızsa kullanıcıyı logout yap

## Token Saklama

- access_token ve refresh_token Keychain’de tutulur
- User profile (id, name, email, provider) UserDefaults’ta tutulabilir (opsiyonel)

## Error Standardı

- API error formatı:
  - { "error": { "code": "...", "message": "..." } }
- ViewModel state:
  - errorMessage (string) veya ErrorState (enum)

## Ekranlar (MVP)

- Auth
  - Google Login
  - Facebook Login
- Recipes
  - RecipeList
  - RecipeDetail (avg_score, count)
  - CreateRecipe (title, instructions, ingredient_ids)
  - Filter (ingredient_ids)
- Profile
  - MyProfile
  - MyRecipes

## UI Prensipleri

- Basit, hızlı, az ekran
- Liste ve filtre her zaman hızlı olmalı
- Recipe detail:
  - title
  - instructions (serbest metin)
  - ingredients list
  - rating summary
  - rate action (1–10)

## Kod Kuralları

- Tekrarlanan string/endpoint sabitleri Core/Networking’de
- Magic number yok (rating min/max gibi sabitler Core/Utils)
- Public API’ler küçük tutulur
- Her feature kendi View + ViewModel + tests (ileride)

## Done Tanımı (iOS tarafı)

- Build geçiyor
- Temel akışlar çalışıyor:
  - login -> list -> detail -> rate
  - create -> listte görünme
  - filter -> sonuç listesi
- 401 refresh akışı çalışıyor
