//
//  Recipe.swift
//  KokteylRecipe
//
//  Data model for Recipe

import Foundation

struct Recipe: Codable, Identifiable {
    let id: Int
    let title: String
    let instructions: String
    let user: User
    let ingredients: [Ingredient]
    let createdAt: String
    let avgScore: Double?
    let ratingCount: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case instructions
        case user
        case ingredients
        case createdAt = "created_at"
        case avgScore = "avg_score"
        case ratingCount = "rating_count"
    }
}

// Request models
struct CreateRecipeRequest: Codable {
    let title: String
    let instructions: String
    let ingredientIds: [Int]
    
    enum CodingKeys: String, CodingKey {
        case title
        case instructions
        case ingredientIds = "ingredient_ids"
    }
}

struct RateRecipeRequest: Codable {
    let score: Int
}

// Response models
struct RecipeListResponse: Codable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [Recipe]
}
