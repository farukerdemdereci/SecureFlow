//
//  DashboardViewModel.swift
//  SecureFlow
//
//  Created by Faruk on 28.11.2026.
//

import Foundation

@MainActor
final class DashboardViewModel {

    private let accountRepository: AccountRepositoryProtocol

    private(set) var viewState: DashboardViewState = .idle {
        didSet {
            onStateChange?(viewState)
        }
    }

    var onStateChange: ((DashboardViewState) -> Void)?

    init(accountRepository: AccountRepositoryProtocol) {
        self.accountRepository = accountRepository
    }

    func loadAccounts(userId: Int) {
        viewState = .loading
        do {
            let accounts = try accountRepository.fetchAccounts(userId: userId)
            viewState = .loaded(accounts)
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }
}
