//
//  TransferViewModel.swift
//  SecureFlow
//
//  Created by Faruk on 20.11.2026.
//

import Foundation

@MainActor
final class TransferViewModel {

    private let service: TransferServiceProtocol
    private let accountRepository: AccountRepositoryProtocol
    private let ibanValidator = IBANValidator()

    private(set) var transferViewState: TransferViewState = .idle {
        didSet {
            onTransferViewStateChange?(transferViewState)
        }
    }

    var onTransferViewStateChange: ((TransferViewState) -> Void)?

    init(service: TransferServiceProtocol, accountRepository: AccountRepositoryProtocol) {
        self.service = service
        self.accountRepository = accountRepository
    }

    // MARK: - Balance

    func fetchBalance(accountId: Int) throws -> Decimal? {
        try accountRepository.fetchAccount(accountId: accountId)?.balance
    }

    // MARK: - Transfer

    func transferAmount(iban: String, accountId: Int, amount: Decimal) async {
        if case .loading = transferViewState { return }

        let normalizedIBAN = ibanValidator.normalizeIBAN(iban)

        guard ibanValidator.validateIBAN(iban: normalizedIBAN) else {
            transferViewState = .error("Geçersiz IBAN.")
            return
        }

        guard amount > 0 else {
            transferViewState = .error("Geçersiz tutar.")
            return
        }

        transferViewState = .loading

        do {
            guard let sender = try accountRepository.fetchAccount(accountId: accountId) else {
                throw LocalAccountTransferError.accountNotFound
            }

            if try accountRepository.fetchAccount(iban: normalizedIBAN) != nil {

                // SwiftData'da kayıtlı hesaba transfer
                let result = try accountRepository.transferBetweenAccounts(
                    fromAccountId: accountId,
                    toIBAN: normalizedIBAN,
                    amount: amount
                )

                transferViewState = .sent(
                    transactionId: result.transactionId,
                    remainingBalance: result.remainingBalance
                )

            } else {

                // Kayıtlı olmayan IBAN: mevcut mock servis akışı
                guard sender.balance >= amount else {
                    throw LocalAccountTransferError.insufficientBalance
                }

                let transactionId = try await service.transfer(
                    iban: normalizedIBAN,
                    amount: amount
                )

                guard let currentSender = try accountRepository.fetchAccount(accountId: accountId) else {
                    throw LocalAccountTransferError.accountNotFound
                }

                guard currentSender.balance >= amount else {
                    throw LocalAccountTransferError.insufficientBalance
                }

                let remainingBalance = currentSender.balance - amount

                try accountRepository.updateBalance(
                    accountId: accountId,
                    newBalance: remainingBalance
                )

                transferViewState = .sent(
                    transactionId: transactionId,
                    remainingBalance: remainingBalance
                )
            }

        } catch {
            transferViewState = .error(error.localizedDescription)
        }
    }

    // MARK: - Saved Recipient

    func getSavedRecipient(forAccountId accountId: Int) throws -> (userId: Int, iban: String)? {
        guard let sender = try accountRepository.fetchAccount(accountId: accountId) else {
            return nil
        }

        let recipientUserId: Int

        switch sender.userId {
        case 1:
            recipientUserId = 2
        case 2:
            recipientUserId = 1
        default:
            return nil
        }

        let accounts = try accountRepository.fetchAccounts(userId: recipientUserId)

        guard let recipient = accounts.first(where: { $0.accountType == .checking }) else {
            return nil
        }

        return (userId: recipientUserId, iban: recipient.iban)
    }
}
