//
//  RecipeListView.swift
//  KokteylRecipe
//
//  Recipe list screen

import SwiftUI

struct RecipeListView: View {
    @StateObject private var viewModel = RecipeListViewModel()
    @State private var showingCreateRecipe = false
    @EnvironmentObject var authSession: AuthSession
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading {
                    ProgressView("Loading recipes...")
                } else if let error = viewModel.errorMessage {
                    VStack {
                        Text("Error: \(error)")
                            .foregroundColor(.red)
                        Button("Retry") {
                            viewModel.fetchRecipes()
                        }
                    }
                } else {
                    List(viewModel.recipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipeId: recipe.id)) {
                            RecipeRowView(recipe: recipe)
                        }
                    }
                }
            }
            .navigationTitle("Recipes")
            .toolbar {
                if authSession.isAuthenticated {
                    Button {
                        showingCreateRecipe = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateRecipe) {
                CreateRecipeView()
            }
            .onAppear {
                viewModel.fetchRecipes()
            }
        }
    }
}

struct RecipeRowView: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(recipe.title)
                .font(.headline)
            
            Text("By \(recipe.user.name)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                if let avgScore = recipe.avgScore {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", avgScore))
                    }
                    Text("(\(recipe.ratingCount) ratings)")
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("\(recipe.ingredients.count) ingredients")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    RecipeListView()
        .environmentObject(AuthSession.shared)
}
