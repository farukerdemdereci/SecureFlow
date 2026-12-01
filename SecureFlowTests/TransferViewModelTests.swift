//
//  TransferViewModelTests.swift
//  SecureFlowTests
//
//  Created by Faruk on 23.11.2026.
//

import Testing
import Foundation

@testable import SecureFlow

@MainActor
struct TransferViewModelTests {
    
    @Test
    func transferFailsWhenBalanceIsInsufficient() async {
        let transferService = MockTransferService()
        let transferViewModel = TransferViewModel(service: transferService)
        
        await transferViewModel.transferAmount(
            iban: "TR24 0004 6000 1688 8000 1214 19",
            balance: 1_000,
            amount: 1_500
        )
        
        guard case .error(let message) = transferViewModel.transferViewState else {
            Issue.record("Beklenen state .error, gelen state: \(transferViewModel.transferViewState)")
            return
        }

        #expect(message == "Geçersiz tutar")
    }
    
    @Test
    func transferFailsWhenAmountIsZero() async {
        let transferService = MockTransferService()
        let transferViewModel = TransferViewModel(service: transferService)
        
        await transferViewModel.transferAmount(
            iban: "TR24 0004 6000 1688 8000 1214 19",
            balance: 1_000,
            amount: 0
        )
        
        guard case .error(let message) = transferViewModel.transferViewState else {
            Issue.record("Beklenen state .error, gelen state: \(transferViewModel.transferViewState)")
            return
        }
        
        #expect(message == "Geçersiz tutar")
    }
    
    @Test
    func transferSucceeds() async {
        let transferService = MockTransferService()
        let transferViewModel = TransferViewModel(service: transferService)
        
        await transferViewModel.transferAmount(
            iban: "TR24 0004 6000 1688 8000 1214 19",
            balance: 1_000,
            amount: 500
        )
        
        guard case .sent(let transactionId, let remainingBalance) = transferViewModel.transferViewState else {
            Issue.record("Beklenen state .sent gelen state: \(transferViewModel.transferViewState)")
            return
        }
        
        #expect(!transactionId.isEmpty)
        #expect(remainingBalance == 500)
    }
    
    @Test
    func transferSetsErrorStateWhenServiceFails() async {
        let transferService = MockTransferService()
        transferService.shouldFail = true

        let transferViewModel = TransferViewModel(service: transferService)

        await transferViewModel.transferAmount(
            iban: "TR24 0004 6000 1688 8000 1214 19",
            balance: 1_000,
            amount: 500
        )

        guard case .error(let message) = transferViewModel.transferViewState else {
            Issue.record("Beklenen state .error, gelen state: \(transferViewModel.transferViewState)")
            return
        }

        #expect(message == "Transfer işlemi başarısız")
    }
    
    @Test
    func transferFailsWhenIBANIsInvalid() async {
        let transferService = MockTransferService()
        let transferViewModel = TransferViewModel(service: transferService)
        
        await transferViewModel.transferAmount(
            iban: "TR24 0004 6000 1688 8000 1214 18",
            balance: 1_000,
            amount: 500
        )
        
        guard case .error(let message) = transferViewModel.transferViewState else {
            Issue.record("Beklenen state .error, gelen state: \(transferViewModel.transferViewState)")
            return
        }
        
        #expect(message == "Geçersiz iban")
    }
}
