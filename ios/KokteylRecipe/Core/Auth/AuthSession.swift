//
//  AuthSession.swift
//  KokteylRecipe
//
//  Global authentication state management

import Foundation
import Combine

class AuthSession: ObservableObject {
    static let shared = AuthSession()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    private let keychain = KeychainManager.shared
    
    private init() {
        // Check if tokens exist on init
        isAuthenticated = keychain.getAccessToken() != nil
    }
    
    func login(authResponse: AuthResponse) {
        keychain.saveAccessToken(authResponse.accessToken)
        keychain.saveRefreshToken(authResponse.refreshToken)
        currentUser = authResponse.user
        isAuthenticated = true
    }
    
    func logout() {
        keychain.clearAll()
        currentUser = nil
        isAuthenticated = false
    }
    
    func getAccessToken() -> String? {
        return keychain.getAccessToken()
    }
    
    func getRefreshToken() -> String? {
        return keychain.getRefreshToken()
    }
    
    func updateAccessToken(_ token: String) {
        keychain.saveAccessToken(token)
    }
}
