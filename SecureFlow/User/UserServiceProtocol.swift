//
//  UserServiceProtocol.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import Foundation

protocol UserServiceProtocol {
    func fetchUser() async throws -> User
}
