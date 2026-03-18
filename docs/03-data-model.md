# Veri Modeli

## User

- id
- email
- name
- provider (google | facebook)
- created_at

## Recipe

- id
- title
- instructions (serbest metin)
- user_id
- created_at

## Ingredient

- id
- name

## RecipeIngredient

- recipe_id
- ingredient_id

## Rating

- id
- recipe_id
- user_id
- score (1–10)
- created_at
