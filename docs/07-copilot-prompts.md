# Copilot / AI Prompts & Kurallar

## Amaç

- SOLID + OOP uyumlu kod üretmek
- Minimal model ile ilerlemek (gereksiz tablo/entity yok)
- Efficient query (N+1 yok, index ve prefetch var)
- Backend ve iOS paralel geliştirilebilir olmalı (strict dependency yok)

---

## Global Kurallar (Her zaman)

1. Önce dokümanlara bak:

- docs/02-requirements.md
- docs/03-data-model.md
- docs/04-api-contract.md
- docs/05-ios-guidelines.md
- docs/06-backend-guidelines.md

2. Scope dışı feature ekleme:

- Yeni model/endpoint/ekran ekleme -> ancak requirements’a eklenmişse.

3. Minimalist yaklaşım:

- Yeni model eklemek yerine mevcut modeli genişletmeyi düşün.
- “Nice-to-have” alanlar ekleme (quantity, units, comments, favorites yok).

4. SOLID:

- Single Responsibility: view, viewmodel, service, repository ayrımı.
- Open/Closed: genişletilebilir ama mevcut kodu bozmayan tasarım.
- Dependency Inversion: üst seviye kod alt seviye implementasyona bağlı olmasın (interface/abstraction).

5. OOP netliği:

- iOS: ViewModel + Service + Client ayrımı.
- Backend: ViewSet/Controller + Service + Repository (Query layer) ayrımı.

6. Performans:

- Django list/detail endpoint’lerinde select_related / prefetch_related kullan.
- N+1 oluşuyorsa düzelt.
- Sorgu sayısını azalt (tek endpoint içinde computed summary).
- Gerekli alanları seç (only/defer) gerektiğinde.

7. Backend-Frontend bağımsızlığı:

- API contract değişmeden iOS mock data ile ilerlenebilir.
- Backend: serializer response shape sabit tut.
- iOS: API client interface ile mock implementasyon destekle.

---

## Kod Üretim Standardı (Beklenen Çıktı)

AI her görevde şu formatta cevap üretmeli:

1. Plan (kısa maddeler)
2. Dosya/klasör listesi (hangi dosyalar değişecek)
3. Kod (tam ve çalışır)
4. Notlar (migration, test, edge case)

---

## Backend Prompt Şablonu (Django / DRF)

### Prompt

"Bu repodaki dokümanlara göre Django/DRF ile [FEATURE] implement et.

- docs/02-requirements.md ve docs/03-data-model.md dışına çıkma.
- Yeni model ekleme.
- Query verimliliği: N+1 olmayacak.
- Service + Repository (query layer) ayrımı kullan.
- Response şekli docs/04-api-contract.md ile uyumlu olsun.
- Gerekli serializer ve testleri yaz."

### Ek Kontroller

- Recipe list endpoint:
  - ingredient filter: ingredient_ids=1,2,3
  - ingredients nested list dönmeli
  - rating summary gerekiyorsa computed field veya annotate
- Rating upsert:
  - unique(user_id, recipe_id)
  - score 1..10 validation

---

## iOS Prompt Şablonu (SwiftUI / MVVM)

### Prompt

"Bu repodaki dokümanlara göre SwiftUI + MVVM ile [SCREEN/FEATURE] yaz.

- Minimum iOS 16.
- Networking URLSession.
- API contract docs/04-api-contract.md ile birebir uyum.
- Token saklama Keychain.
- View sadece UI; iş mantığı ViewModel’de.
- Service katmanı üzerinden API çağır.
- Mock API service ile paralel geliştirmeye uygun tasarla."

### UI Kuralları

- Liste ekranı: loading / empty / error state
- Detay ekranı: rating summary + rate action (1..10)
- Filtre: ingredient seçimi -> recipe list query

---

## Repository / Query Layer Kuralı (Backend)

- ORM sorguları ViewSet içinde yazılmaz.
- Query fonksiyonları repository/query module içinde olur.
- Service, repository fonksiyonlarını çağırır.
- ViewSet sadece request/response yönetir.

---

## “Yeni Şey Eklemeden Önce” Checklist

- Bu şey requirements’ta var mı?
- Data modelde yeri var mı?
- API contract bunu taşıyor mu?
- iOS guideline ile uyumlu mu?
  Eğer 1 tanesi bile hayırsa -> ekleme.

---

## Kabul Kriterleri (MVP)

- login -> list -> detail -> rate çalışıyor
- create recipe -> listte görünür
- filter -> sonuç döner
- rating upsert çalışır
- N+1 yok (prefetch/select_related)
- Gereksiz model yok
- iOS mock ile backend bağımsız geliştirilebilir
- Test eklenmeyen PR kabul edilmez (MVP kapsamındaki değişikliklerde)
