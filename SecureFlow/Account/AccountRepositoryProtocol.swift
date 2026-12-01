//
//  AccountRepositoryProtocol.swift
//  SecureFlow
//
//  Created by Faruk on 24.11.2026.
//

import Foundation

protocol AccountRepositoryProtocol {
    func fetchAccounts(userId: Int) throws -> [Account]
    func fetchAccount(accountId: Int) throws -> Account?
    func fetchAccount(iban: String) throws -> Account?
    func updateBalance(accountId: Int, newBalance: Decimal) throws
    func fetchTransactions(accountId: Int) throws -> [Transaction]

    func transferBetweenAccounts(
        fromAccountId: Int,
        toIBAN: String,
        amount: Decimal
    ) throws -> (transactionId: String, remainingBalance: Decimal)
}
