//
//  UserViewModelTests.swift
//  SecureFlowTests
//
//  Created by Faruk on 19.11.2026.
//

import Testing

@testable import SecureFlow

@MainActor
struct UserViewModelTests {
    
    @Test
    func fetchUserSetsLoadedState() async {
        let userService = MockUserService()
        let userViewModel = UserViewModel(service: userService)
        
        await userViewModel.fetchUser()
        
        if case .loaded(let user) = userViewModel.viewState {
            #expect(user.name == "Faruk")
        } else {
            Issue.record("Beklenen state .loaded, gelen state: \(userViewModel.viewState)")
        }
    }
    
    @Test
    func fetchUserSetsErrorState() async {
        let userService = MockUserService()
        userService.shouldFail = true
        
        let userViewModel = UserViewModel(service: userService)
        
        await userViewModel.fetchUser()
        
        if case .error(let message) = userViewModel.viewState {
            #expect(!message.isEmpty)
        } else {
            Issue.record("Beklenen state .error, gelen state: \(userViewModel.viewState)")
        }
    }
    
    @Test
    func initialStateIsIdle() async {
        let userService = MockUserService()
        let userViewModel = UserViewModel(service: userService)
        
        guard case .idle = userViewModel.viewState else {
            Issue.record("Beklenen state .idle, gelen state: \(userViewModel.viewState)")
            return
        }
    }
    
    @Test
    func fetchUserSetsLoadingState() async {
        let userService = MockUserService()
        let userViewModel = UserViewModel(service: userService)

        var states: [ViewState] = []

        userViewModel.onStateChange = { state in
            states.append(state)
        }

        await userViewModel.fetchUser()

        guard let firstState = states.first else {
            Issue.record("Hiç state değişimi gerçekleşmedi.")
            return
        }
        
        guard case .loading = firstState else {
            Issue.record("İlk state .loading değildi.")
            return
        }
    }
}
