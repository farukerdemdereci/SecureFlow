//
//  UserViewModel.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import Foundation

@MainActor
final class UserViewModel {
    private let service: UserServiceProtocol
    
    var onStateChange: ((ViewState) -> Void)? // viewModel ne zaman haber verecegine, viewController ise haber geldiginde ne yapacagina karar veriyor
    
    private(set) var viewState: ViewState = .idle {
        didSet {
            onStateChange?(viewState)
        }
    }
    
    init(service: UserServiceProtocol) {
        self.service = service
    }
    
    func fetchUser() async {
        viewState = .loading
        
        do {
            let user = try await service.fetchUser()
            viewState = .loaded(user)
            
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }
}
