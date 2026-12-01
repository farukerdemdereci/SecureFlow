//
//  TransactionHistoryViewModel.swift
//  SecureFlow
//
//  Created by Faruk on 30.11.2026.
//

import Foundation

enum TransactionHistoryViewState {
    case idle
    case loading
    case loaded([Transaction])
    case error(String)
}

@MainActor
final class TransactionHistoryViewModel {

    private let accountRepository: AccountRepositoryProtocol

    private(set) var viewState: TransactionHistoryViewState = .idle {
        didSet {
            onStateChange?(viewState)
        }
    }

    var onStateChange: ((TransactionHistoryViewState) -> Void)?

    init(accountRepository: AccountRepositoryProtocol) {
        self.accountRepository = accountRepository
    }

    func loadTransactions(accountId: Int) {
        viewState = .loading

        do {
            let transactions = try accountRepository.fetchTransactions(accountId: accountId)
            viewState = .loaded(transactions)
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }
}
