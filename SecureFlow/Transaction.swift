//
//  Transaction.swift
//  SecureFlow
//
//  Created by Faruk on 24.11.2026.
//

import Foundation
import SwiftData

enum TransactionType: String, Codable {
    case incoming
    case outgoing
}

@Model
final class Transaction {

    var id: String
    var transferId: String
    var accountId: Int
    var counterpartyIBAN: String
    var amount: Decimal
    var date: Date
    var type: TransactionType

    init(
        id: String = UUID().uuidString,
        transferId: String,
        accountId: Int,
        counterpartyIBAN: String,
        amount: Decimal,
        date: Date = .now,
        type: TransactionType
    ) {
        self.id = id
        self.transferId = transferId
        self.accountId = accountId
        self.counterpartyIBAN = counterpartyIBAN
        self.amount = amount
        self.date = date
        self.type = type
    }
}
