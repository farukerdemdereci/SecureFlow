//
//  AccountRepository.swift
//  SecureFlow
//
//  Created by Faruk on 25.11.2026.
//

import Foundation
import SwiftData

@MainActor
final class AccountRepository: AccountRepositoryProtocol {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Fetch

    func fetchAccounts(userId: Int) throws -> [Account] {
        let descriptor = FetchDescriptor<Account>(
            predicate: #Predicate { $0.userId == userId }
        )
        return try context.fetch(descriptor)
    }

    func fetchAccount(accountId: Int) throws -> Account? {
        let descriptor = FetchDescriptor<Account>(
            predicate: #Predicate { $0.id == accountId }
        )
        return try context.fetch(descriptor).first
    }

    func fetchAccount(iban: String) throws -> Account? {
        let descriptor = FetchDescriptor<Account>(
            predicate: #Predicate { $0.iban == iban }
        )
        return try context.fetch(descriptor).first
    }

    // MARK: - Transfer

    func transferBetweenAccounts(
        fromAccountId: Int,
        toIBAN: String,
        amount: Decimal
    ) throws -> (transactionId: String, remainingBalance: Decimal) {

        guard amount > 0 else {
            throw LocalAccountTransferError.invalidAmount
        }

        guard let sender = try fetchAccount(accountId: fromAccountId),
              let recipient = try fetchAccount(iban: toIBAN) else {
            throw LocalAccountTransferError.accountNotFound
        }

        guard sender.id != recipient.id else {
            throw LocalAccountTransferError.sameAccount
        }

        guard sender.balance >= amount else {
            throw LocalAccountTransferError.insufficientBalance
        }

        let transactionId = UUID().uuidString
        let date = Date()

        let outgoing = Transaction(
            transferId: transactionId,
            accountId: sender.id,
            counterpartyIBAN: recipient.iban,
            amount: amount,
            date: date,
            type: .outgoing
        )

        let incoming = Transaction(
            transferId: transactionId,
            accountId: recipient.id,
            counterpartyIBAN: sender.iban,
            amount: amount,
            date: date,
            type: .incoming
        )

        sender.balance -= amount
        recipient.balance += amount

        context.insert(outgoing)
        context.insert(incoming)

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }

        return (
            transactionId: transactionId,
            remainingBalance: sender.balance
        )
    }

    
    func fetchTransactions(accountId: Int) throws -> [Transaction] {
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate { $0.accountId == accountId },
            sortBy: [SortDescriptor(\Transaction.date, order: .reverse)]
        )

        return try context.fetch(descriptor)
    }

    // MARK: - Update Balance

    func updateBalance(accountId: Int, newBalance: Decimal) throws {
        guard let account = try fetchAccount(accountId: accountId) else {
            throw LocalAccountTransferError.accountNotFound
        }

        account.balance = newBalance

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    // MARK: - Seed User 1

    func seedAccountsIfNeeded() throws {
        let accounts = try context.fetch(FetchDescriptor<Account>())
        guard accounts.isEmpty else { return }

        let firstAccount = Account(
            id: 1,
            userId: 1,
            iban: "TR400099900000000000100001",
            balance: 10_000,
            accountType: .checking
        )

        let secondAccount = Account(
            id: 2,
            userId: 1,
            iban: "TR130099900000000000100002",
            balance: 25_000,
            accountType: .savings
        )

        context.insert(firstAccount)
        context.insert(secondAccount)
        try context.save()
    }

    // MARK: - Seed User 2

    func seedSecondUserIfNeeded() throws {
        let accounts = try fetchAccounts(userId: 2)
        guard accounts.isEmpty else { return }

        let account = Account(
            id: 3,
            userId: 2,
            iban: "TR330006100519786457841326",
            balance: 15_000,
            accountType: .checking
        )

        context.insert(account)
        try context.save()
    }
}

// MARK: - Errors

enum LocalAccountTransferError: LocalizedError {
    case accountNotFound
    case sameAccount
    case invalidAmount
    case insufficientBalance

    var errorDescription: String? {
        switch self {
        case .accountNotFound:
            return "Hesap bulunamadı."
        case .sameAccount:
            return "Aynı hesaba para gönderemezsiniz."
        case .invalidAmount:
            return "Geçersiz tutar."
        case .insufficientBalance:
            return "Yetersiz bakiye."
        }
    }
}
