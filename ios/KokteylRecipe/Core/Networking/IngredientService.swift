//
//  IngredientService.swift
//  KokteylRecipe
//
//  Ingredient data service

import Foundation

class IngredientService {
    private let client = APIClient.shared
    
    func getIngredients(completion: @escaping (Result<[Ingredient], APIError>) -> Void) {
        client.request(endpoint: "/ingredients/", method: .get, completion: completion)
    }
}
