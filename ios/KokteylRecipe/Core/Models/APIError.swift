//
//  APIError.swift
//  KokteylRecipe
//
//  API error models and handling

import Foundation

struct APIErrorResponse: Codable {
    let error: ErrorDetail
    
    struct ErrorDetail: Codable {
        let code: String
        let message: String
    }
}

enum APIError: Error, LocalizedError {
    case unauthorized
    case forbidden
    case notFound
    case validationError(String)
    case serverError(String)
    case networkError(Error)
    case decodingError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Authentication required"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .validationError(let message):
            return message
        case .serverError(let message):
            return message
        case .networkError(let error):
            return error.localizedDescription
        case .decodingError:
            return "Failed to parse response"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}
