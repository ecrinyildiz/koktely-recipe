//
//  User.swift
//  KokteylRecipe
//
//  Data model for User

import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let email: String
    let name: String
    let provider: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case name
        case provider
        case createdAt = "created_at"
    }
}
