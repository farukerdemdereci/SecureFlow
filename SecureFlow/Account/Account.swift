//
//  Account.swift
//  SecureFlow
//
//  Created by Faruk on 24.11.2026.
//

import Foundation
import SwiftData

@Model // Saklamak istedigimiz veri modelini tanimlar. 
final class Account {
    var id: Int
    var userId: Int
    var iban: String
    var balance: Decimal
    var accountType: AccountType
    
    init(id: Int, userId: Int, iban: String, balance: Decimal, accountType: AccountType) {
        self.id = id
        self.userId = userId
        self.iban = iban
        self.balance = balance
        self.accountType = accountType
    }
}

enum AccountType: String, Codable {
    case checking
    case savings
}
