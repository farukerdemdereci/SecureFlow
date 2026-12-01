//
//  IBANValidator.swift
//  SecureFlow
//
//  Created by Faruk on 23.11.2026.
//

import Foundation

final class IBANValidator {
    func normalizeIBAN(_ iban: String) -> String {
        iban
            .filter { !$0.isWhitespace }
            .uppercased()
    }
    
    func validateIBAN(iban: String) -> Bool {
        let normalized = normalizeIBAN(iban)
        let bytes = Array(normalized.utf8)

        guard bytes.count == 26,
              normalized.hasPrefix("TR") else {
            return false
        }

        let isDigit: (UInt8) -> Bool = {
            (48...57).contains($0)
        }

        let isLetter: (UInt8) -> Bool = {
            (65...90).contains($0)
        }

        guard bytes.allSatisfy({ isDigit($0) || isLetter($0) }),
              bytes[2...8].allSatisfy(isDigit),
              bytes[9] == 48 else {
            return false
        }

        let reordered = Array(bytes.dropFirst(4))
                      + Array(bytes.prefix(4))

        var remainder = 0

        for byte in reordered {
            if isDigit(byte) {
                remainder = (remainder * 10 + Int(byte - 48)) % 97
            } else {
                let value = Int(byte - 65) + 10
                remainder = (remainder * 100 + value) % 97
            }
        }

        return remainder == 1
    }
}
