//
//  IBANValidatorTests.swift
//  SecureFlowTests
//
//  Created by Faruk on 23.11.2026.
//

import Testing

@testable import SecureFlow

@MainActor
struct IBANValidatorTests {

    @Test
    func validateIBANSucceedsForValidIBAN() {
        let validator = IBANValidator()
        
        let result = validator.validateIBAN(iban: "TR24 0004 6000 1688 8000 1214 19")
        
        #expect(result)
    }
    
    @Test
    func validateIBANAcceptsLowercaseAndSpaces() {
        let validator = IBANValidator()

        let result = validator.validateIBAN(iban: "tr24 0004 6000 1688 8000 1214 19")

        #expect(result)
    }
    
    @Test
    func validateIBANFailsForInvalidLength() {
        let validator = IBANValidator()
        
        let result = validator.validateIBAN(iban: "TR24 0004 6000 1688 8000 1214 1")
        
        #expect(!result)
    }
    
    @Test
    func validateIBANFailsForInvalidChecksum() {
        let validator = IBANValidator()
        
        let result = validator.validateIBAN(iban: "TR24 0004 6000 1688 8000 1214 18")
        
        #expect(!result)
    }
}
