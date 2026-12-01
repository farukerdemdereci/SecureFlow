//
//  MockUserService.swift
//  SecureFlow
//
//  Created by Faruk on 19.11.2026.
//

import Foundation

final class MockUserService: UserServiceProtocol {
    var shouldFail = false
    
    func fetchUser() async throws -> User {
        if shouldFail {
            throw NetworkError.invalidResponse
        }
        
        let user = User(
            id: 1,
            name: "Faruk",
            username: "federeci",
            email: "",
            address: Address(
                street: "Bulgurlu",
                suite: "6",
                city: "İstanbul",
                zipcode: "34696",
                geo: Geo(
                    lat: "1",
                    lng: "1"
                )
            ),
            phone: "111",
            company: nil
        )
        return user
    }
}
