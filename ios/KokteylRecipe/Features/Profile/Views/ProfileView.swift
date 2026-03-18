//
//  ProfileView.swift
//  KokteylRecipe
//
//  User profile screen

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authSession: AuthSession
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        NavigationView {
            List {
                if let user = authSession.currentUser {
                    Section("Profile") {
                        HStack {
                            Text("Name")
                            Spacer()
                            Text(user.name)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Email")
                            Spacer()
                            Text(user.email)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Provider")
                            Spacer()
                            Text(user.provider.capitalized)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section("My Recipes") {
                    if viewModel.isLoading {
                        ProgressView()
                    } else if viewModel.recipes.isEmpty {
                        Text("No recipes yet")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(viewModel.recipes) { recipe in
                            NavigationLink(destination: RecipeDetailView(recipeId: recipe.id)) {
                                VStack(alignment: .leading) {
                                    Text(recipe.title)
                                        .font(.headline)
                                    Text("\(recipe.ingredients.count) ingredients")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                
                Section {
                    Button("Logout") {
                        authSession.logout()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                if let userId = authSession.currentUser?.id {
                    viewModel.fetchUserRecipes(userId: userId)
                }
            }
        }
    }
}

class ProfileViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service = RecipeService()
    
    func fetchUserRecipes(userId: Int) {
        isLoading = true
        
        service.getUserRecipes(userId: userId) { [weak self] result in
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

#Preview {
    ProfileView()
        .environmentObject(AuthSession.shared)
}
