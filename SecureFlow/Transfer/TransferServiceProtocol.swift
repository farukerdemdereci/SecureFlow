//
//  TransferServiceProtocol.swift
//  SecureFlow
//
//  Created by Faruk on 20.11.2026.
//

import Foundation

protocol TransferServiceProtocol {
    func transfer(iban: String, amount: Decimal) async throws -> String
}
