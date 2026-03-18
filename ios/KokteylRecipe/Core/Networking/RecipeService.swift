//
//  RecipeService.swift
//  KokteylRecipe
//
//  Recipe data service

import Foundation

class RecipeService {
    private let client = APIClient.shared
    
    func getRecipes(ingredientIds: [Int]? = nil, completion: @escaping (Result<RecipeListResponse, APIError>) -> Void) {
        var endpoint = "/recipes/"
        
        if let ids = ingredientIds, !ids.isEmpty {
            let idsString = ids.map { String($0) }.joined(separator: ",")
            endpoint += "?ingredient_ids=\(idsString)"
        }
        
        client.request(endpoint: endpoint, method: .get, completion: completion)
    }
    
    func getRecipe(id: Int, completion: @escaping (Result<Recipe, APIError>) -> Void) {
        client.request(endpoint: "/recipes/\(id)/", method: .get, completion: completion)
    }
    
    func createRecipe(title: String, instructions: String, ingredientIds: [Int], completion: @escaping (Result<Recipe, APIError>) -> Void) {
        let request = CreateRecipeRequest(title: title, instructions: instructions, ingredientIds: ingredientIds)
        client.request(endpoint: "/recipes/", method: .post, body: request, requiresAuth: true, completion: completion)
    }
    
    func rateRecipe(id: Int, score: Int, completion: @escaping (Result<[String: Any], APIError>) -> Void) {
        let request = RateRecipeRequest(score: score)
        // Note: This uses a simple dict response, not a Codable struct
        client.request(endpoint: "/recipes/\(id)/rate/", method: .post, body: request, requiresAuth: true) { (result: Result<RateResponse, APIError>) in
            switch result {
            case .success(let response):
                completion(.success(["score": response.score, "created": response.created]))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func getUserRecipes(userId: Int, completion: @escaping (Result<RecipeListResponse, APIError>) -> Void) {
        client.request(endpoint: "/users/\(userId)/recipes/", method: .get, completion: completion)
    }
}

// Helper response struct for rating
private struct RateResponse: Codable {
    let score: Int
    let created: Bool
}
