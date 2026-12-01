//
//  TransferService.swift
//  SecureFlow
//
//  Created by Faruk on 20.11.2026.
//

import Foundation

class TransferService: TransferServiceProtocol {
    func transfer(iban: String, amount: Decimal) async throws -> String {
        return UUID().uuidString
    }
}
