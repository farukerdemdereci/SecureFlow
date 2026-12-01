//
//  NetworkError.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError
    case noConnection
}

func handleError(_ error: NetworkError) {
    switch error {
    case .invalidURL:
        print("Geçersiz URL adresi.")
    case .invalidResponse:
        print("Sunucudan geçersiz bir yanıt alındı.")
    case .httpError(statusCode: let statusCode):
        print("Sunucu hatası oluştu. Hata kodu: \(statusCode)")
    case .decodingError:
        print("Gelen veri işlenemedi.")
    case .noConnection:
        print("İnternet bağlantınızı kontrol edin.")
    }
}
