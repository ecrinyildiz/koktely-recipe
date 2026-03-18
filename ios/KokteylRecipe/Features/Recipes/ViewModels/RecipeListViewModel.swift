//
//  RecipeListViewModel.swift
//  KokteylRecipe
//
//  ViewModel for recipe list

import Foundation
import Combine

class RecipeListViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service = RecipeService()
    private var cancellables = Set<AnyCancellable>()
    
    func fetchRecipes(ingredientIds: [Int]? = nil) {
        isLoading = true
        errorMessage = nil
        
        service.getRecipes(ingredientIds: ingredientIds) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let response):
                    self?.recipes = response.results
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
