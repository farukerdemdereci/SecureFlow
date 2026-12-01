//
//  UserService.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import Foundation

final class UserService: UserServiceProtocol {
    private let session: URLSession // internete cikmamizi saglayan mekanizma
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetchUser() async throws -> User {
        let result: User = try await request()
        return result
    }
    
    func request<T: Decodable>() async throws -> T {
        guard let url = URL(string: APIConstants.url) else {
            print("Invalid URL")
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url) // istegi tanimliyor
        request.httpMethod = "GET"
        
        let (data, response) = try await session.data(for: request)
    
        guard let httpResponse = response as? HTTPURLResponse else {
            print("Invalid response")
            throw NetworkError.invalidResponse
        }
        
        guard(200...299).contains(httpResponse.statusCode) else {
            print("HTTP Error: \(httpResponse.statusCode)")
            throw NetworkError.httpError(statusCode: httpResponse.statusCode)
        }
    
        return try JSONDecoder().decode(T.self, from: data)
    }
}
