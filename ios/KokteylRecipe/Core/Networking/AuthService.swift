//
//  AuthService.swift
//  KokteylRecipe
//
//  Authentication service

import Foundation

class AuthService {
    private let client = APIClient.shared
    
    func loginWithGoogle(idToken: String, completion: @escaping (Result<AuthResponse, APIError>) -> Void) {
        let request = GoogleAuthRequest(idToken: idToken)
        client.request(endpoint: "/auth/google", method: .post, body: request, completion: completion)
    }
    
    func loginWithFacebook(accessToken: String, completion: @escaping (Result<AuthResponse, APIError>) -> Void) {
        let request = FacebookAuthRequest(accessToken: accessToken)
        client.request(endpoint: "/auth/facebook", method: .post, body: request, completion: completion)
    }
    
    func getCurrentUser(completion: @escaping (Result<User, APIError>) -> Void) {
        client.request(endpoint: "/auth/me", method: .get, requiresAuth: true, completion: completion)
    }
    
    func logout(completion: @escaping (Result<[String: Bool], APIError>) -> Void) {
        client.request(endpoint: "/auth/logout", method: .post, requiresAuth: true, completion: completion)
    }
}
