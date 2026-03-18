//
//  CreateRecipeView.swift
//  KokteylRecipe
//
//  Create recipe screen

import SwiftUI

struct CreateRecipeView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CreateRecipeViewModel()
    @StateObject private var ingredientViewModel = IngredientListViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Recipe Details") {
                    TextField("Title", text: $viewModel.title)
                    
                    TextEditor(text: $viewModel.instructions)
                        .frame(minHeight: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.2))
                        )
                }
                
                Section("Ingredients") {
                    if ingredientViewModel.isLoading {
                        ProgressView()
                    } else {
                        ForEach(ingredientViewModel.ingredients) { ingredient in
                            HStack {
                                Text(ingredient.name)
                                Spacer()
                                if viewModel.selectedIngredientIds.contains(ingredient.id) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                toggleIngredient(ingredient.id)
                            }
                        }
                    }
                }
                
                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("New Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.createRecipe()
                    }
                    .disabled(!viewModel.canSubmit || viewModel.isCreating)
                }
            }
            .onAppear {
                ingredientViewModel.fetchIngredients()
            }
            .onChange(of: viewModel.createdRecipe) { recipe in
                if recipe != nil {
                    dismiss()
                }
            }
        }
    }
    
    private func toggleIngredient(_ id: Int) {
        if let index = viewModel.selectedIngredientIds.firstIndex(of: id) {
            viewModel.selectedIngredientIds.remove(at: index)
        } else {
            viewModel.selectedIngredientIds.append(id)
        }
    }
}

// Helper ViewModel for ingredient list
class IngredientListViewModel: ObservableObject {
    @Published var ingredients: [Ingredient] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service = IngredientService()
    
    func fetchIngredients() {
        isLoading = true
        
        service.getIngredients { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let ingredients):
                    self?.ingredients = ingredients
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}

#Preview {
    CreateRecipeView()
}
