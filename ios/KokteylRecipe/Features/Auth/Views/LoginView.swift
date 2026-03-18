//
//  LoginView.swift
//  KokteylRecipe
//
//  Login screen (placeholder for social auth)

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authSession: AuthSession
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Image(systemName: "wineglass")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("Kokteyl Recipe")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Sign in to create and rate recipes")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 16) {
                    // Placeholder for Google Sign-In
                    Button {
                        // TODO: Implement Google Sign-In
                        showError("Google Sign-In not implemented yet")
                    } label: {
                        HStack {
                            Image(systemName: "g.circle.fill")
                            Text("Continue with Google")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray, lineWidth: 1)
                        )
                    }
                    
                    // Placeholder for Facebook Sign-In
                    Button {
                        // TODO: Implement Facebook Sign-In
                        showError("Facebook Sign-In not implemented yet")
                    } label: {
                        HStack {
                            Image(systemName: "f.circle.fill")
                            Text("Continue with Facebook")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                
                Text("You can still browse recipes without signing in")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top)
            }
            .padding()
            .navigationTitle("Welcome")
            .alert("Error", isPresented: $showingError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthSession.shared)
}
