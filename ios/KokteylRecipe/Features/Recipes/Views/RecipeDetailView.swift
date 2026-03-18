//
//  RecipeDetailView.swift
//  KokteylRecipe
//
//  Recipe detail screen

import SwiftUI

struct RecipeDetailView: View {
    let recipeId: Int
    
    @StateObject private var viewModel = RecipeDetailViewModel()
    @EnvironmentObject var authSession: AuthSession
    @State private var selectedRating: Int?
    @State private var showingRatingPicker = false
    
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView("Loading...")
                    .padding()
            } else if let recipe = viewModel.recipe {
                VStack(alignment: .leading, spacing: 16) {
                    // Title
                    Text(recipe.title)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    // Author
                    Text("By \(recipe.user.name)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Divider()
                    
                    // Rating Summary
                    if let avgScore = recipe.avgScore {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text(String(format: "%.1f / 10", avgScore))
                                .fontWeight(.semibold)
                            Text("(\(recipe.ratingCount) ratings)")
                                .foregroundColor(.secondary)
                        }
                    } else {
                        Text("No ratings yet")
                            .foregroundColor(.secondary)
                    }
                    
                    // Rate button
                    if authSession.isAuthenticated {
                        Button("Rate This Recipe") {
                            showingRatingPicker = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    
                    if viewModel.ratingSuccess {
                        Text("Rating submitted!")
                            .foregroundColor(.green)
                    }
                    
                    Divider()
                    
                    // Ingredients
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ingredients")
                            .font(.headline)
                        
                        ForEach(recipe.ingredients) { ingredient in
                            Text("• \(ingredient.name)")
                        }
                    }
                    
                    Divider()
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Instructions")
                            .font(.headline)
                        
                        Text(recipe.instructions)
                            .lineSpacing(4)
                    }
                }
                .padding()
            } else if let error = viewModel.errorMessage {
                Text("Error: \(error)")
                    .foregroundColor(.red)
                    .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.fetchRecipe(id: recipeId)
        }
        .sheet(isPresented: $showingRatingPicker) {
            RatingPickerView(isPresented: $showingRatingPicker) { rating in
                viewModel.rateRecipe(score: rating)
            }
        }
    }
}

struct RatingPickerView: View {
    @Binding var isPresented: Bool
    let onRate: (Int) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Rate this recipe")
                    .font(.headline)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 16) {
                    ForEach(1...10, id: \.self) { rating in
                        Button {
                            onRate(rating)
                            isPresented = false
                        } label: {
                            Text("\(rating)")
                                .font(.title)
                                .frame(width: 60, height: 60)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding()
            }
            .navigationBarItems(trailing: Button("Cancel") {
                isPresented = false
            })
        }
    }
}

#Preview {
    NavigationView {
        RecipeDetailView(recipeId: 1)
            .environmentObject(AuthSession.shared)
    }
}
