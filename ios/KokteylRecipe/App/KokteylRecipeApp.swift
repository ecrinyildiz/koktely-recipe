//
//  KokteylRecipeApp.swift
//  KokteylRecipe
//
//  App entry point

import SwiftUI

@main
struct KokteylRecipeApp: App {
    @StateObject private var authSession = AuthSession.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authSession)
        }
    }
}
