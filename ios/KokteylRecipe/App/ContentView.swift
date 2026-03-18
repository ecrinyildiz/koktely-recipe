//
//  ContentView.swift
//  KokteylRecipe
//
//  Main app view with tab navigation

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authSession: AuthSession
    
    var body: some View {
        TabView {
            RecipeListView()
                .tabItem {
                    Label("Recipes", systemImage: "list.bullet")
                }
            
            if authSession.isAuthenticated {
                ProfileView()
                    .tabItem {
                        Label("Profile", systemImage: "person")
                    }
            } else {
                LoginView()
                    .tabItem {
                        Label("Login", systemImage: "person.circle")
                    }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthSession.shared)
}
