//
//  Ingredient.swift
//  KokteylRecipe
//
//  Data model for Ingredient

import Foundation

struct Ingredient: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
}
