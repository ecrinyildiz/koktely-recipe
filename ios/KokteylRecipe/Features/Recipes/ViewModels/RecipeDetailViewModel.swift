//
//  RecipeDetailViewModel.swift
//  KokteylRecipe
//
//  ViewModel for recipe detail

import Foundation

class RecipeDetailViewModel: ObservableObject {
    @Published var recipe: Recipe?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isRating = false
    @Published var ratingSuccess = false
    
    private let service = RecipeService()
    
    func fetchRecipe(id: Int) {
        isLoading = true
        errorMessage = nil
        
        service.getRecipe(id: id) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let recipe):
                    self?.recipe = recipe
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func rateRecipe(score: Int) {
        guard let recipeId = recipe?.id else { return }
        
        isRating = true
        errorMessage = nil
        ratingSuccess = false
        
        service.rateRecipe(id: recipeId, score: score) { [weak self] result in
            DispatchQueue.main.async {
                self?.isRating = false
                
                switch result {
                case .success:
                    self?.ratingSuccess = true
                    // Refresh recipe to get updated ratings
                    self?.fetchRecipe(id: recipeId)
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
