//
//  CreateRecipeViewModel.swift
//  KokteylRecipe
//
//  ViewModel for recipe creation

import Foundation

class CreateRecipeViewModel: ObservableObject {
    @Published var title = ""
    @Published var instructions = ""
    @Published var selectedIngredientIds: [Int] = []
    @Published var isCreating = false
    @Published var errorMessage: String?
    @Published var createdRecipe: Recipe?
    
    private let service = RecipeService()
    
    var canSubmit: Bool {
        !title.isEmpty && !instructions.isEmpty && !selectedIngredientIds.isEmpty
    }
    
    func createRecipe() {
        guard canSubmit else { return }
        
        isCreating = true
        errorMessage = nil
        
        service.createRecipe(
            title: title,
            instructions: instructions,
            ingredientIds: selectedIngredientIds
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.isCreating = false
                
                switch result {
                case .success(let recipe):
                    self?.createdRecipe = recipe
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
