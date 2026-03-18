//
//  APIClient.swift
//  KokteylRecipe
//
//  Core network client with token management

import Foundation

class APIClient {
    static let shared = APIClient()
    
    private let baseURL = "http://localhost:8000/api"
    private let session = URLSession.shared
    private let authSession = AuthSession.shared
    
    private init() {}
    
    enum HTTPMethod: String {
        case get = "GET"
        case post = "POST"
        case put = "PUT"
        case delete = "DELETE"
    }
    
    // MARK: - Request Methods
    
    func request<T: Decodable>(
        endpoint: String,
        method: HTTPMethod = .get,
        body: Encodable? = nil,
        requiresAuth: Bool = false,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        guard let url = URL(string: baseURL + endpoint) else {
            completion(.failure(.unknown))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token if required
        if requiresAuth, let token = authSession.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Add body if present
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                completion(.failure(.decodingError))
                return
            }
        }
        
        executeRequest(request, completion: completion)
    }
    
    // MARK: - Private Methods
    
    private func executeRequest<T: Decodable>(
        _ request: URLRequest,
        isRetry: Bool = false,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        let task = session.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            // Handle network error
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.unknown))
                return
            }
            
            // Handle 401 with token refresh (only once)
            if httpResponse.statusCode == 401 && !isRetry {
                self.refreshTokenAndRetry(request, completion: completion)
                return
            }
            
            // Handle error responses
            if httpResponse.statusCode >= 400 {
                if let data = data {
                    self.handleErrorResponse(data, statusCode: httpResponse.statusCode, completion: completion)
                } else {
                    completion(.failure(.serverError("Server error")))
                }
                return
            }
            
            // Handle success response
            guard let data = data else {
                completion(.failure(.unknown))
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let result = try decoder.decode(T.self, from: data)
                completion(.success(result))
            } catch {
                print("Decoding error: \(error)")
                completion(.failure(.decodingError))
            }
        }
        
        task.resume()
    }
    
    private func refreshTokenAndRetry<T: Decodable>(
        _ originalRequest: URLRequest,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        guard let refreshToken = authSession.getRefreshToken() else {
            authSession.logout()
            completion(.failure(.unauthorized))
            return
        }
        
        // Call refresh endpoint
        let refreshRequest = RefreshTokenRequest(refreshToken: refreshToken)
        request(endpoint: "/auth/refresh", method: .post, body: refreshRequest) { [weak self] (result: Result<RefreshTokenResponse, APIError>) in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                // Update access token
                self.authSession.updateAccessToken(response.accessToken)
                
                // Retry original request
                var retryRequest = originalRequest
                retryRequest.setValue("Bearer \(response.accessToken)", forHTTPHeaderField: "Authorization")
                self.executeRequest(retryRequest, isRetry: true, completion: completion)
                
            case .failure:
                // Refresh failed, logout user
                self.authSession.logout()
                completion(.failure(.unauthorized))
            }
        }
    }
    
    private func handleErrorResponse<T>(
        _ data: Data,
        statusCode: Int,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        do {
            let errorResponse = try JSONDecoder().decode(APIErrorResponse.self, from: data)
            
            switch statusCode {
            case 401:
                completion(.failure(.unauthorized))
            case 403:
                completion(.failure(.forbidden))
            case 404:
                completion(.failure(.notFound))
            case 400:
                completion(.failure(.validationError(errorResponse.error.message)))
            default:
                completion(.failure(.serverError(errorResponse.error.message)))
            }
        } catch {
            completion(.failure(.serverError("Server error")))
        }
    }
}
