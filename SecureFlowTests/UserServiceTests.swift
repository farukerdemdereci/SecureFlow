//
//  UserServiceTests.swift
//  SecureFlowTests
//
//  Created by Faruk on 19.11.2026.
//

import Testing

@testable import SecureFlow

@MainActor
struct UserServiceTests {

    @Test
    func testFetchUserSucceedsWhenStatusCodeIs200() async throws {
        let userService = MockUserService()
        
        let user = try await userService.fetchUser()
        
        #expect(user.name == "Faruk")
    }

}
