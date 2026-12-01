//
//  TransferViewState.swift
//  SecureFlow
//
//  Created by Faruk on 20.11.2026.
//

import Foundation

enum TransferViewState {
    case idle
    case loading
    case sent(transactionId: String, remainingBalance: Decimal)
    case error(String)
}
