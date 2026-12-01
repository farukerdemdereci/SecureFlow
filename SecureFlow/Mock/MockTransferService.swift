//
//  MockTransferService.swift
//  SecureFlow
//
//  Created by Faruk on 24.11.2026.
//

import Foundation

final class MockTransferService: TransferServiceProtocol {

    var shouldFail = false

    func transfer(iban: String, amount: Decimal) async throws -> String {
        if shouldFail {
            throw MockTransferError.simulatedFailure
        }

        return "TEST-TX-001"
    }
}

enum MockTransferError: LocalizedError {
    case simulatedFailure

    var errorDescription: String? {
        "Transfer işlemi başarısız"
    }
}
