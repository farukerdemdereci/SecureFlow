//
//  SceneDelegate.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import UIKit
import SwiftData

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    private var modelContainer: ModelContainer?
    private var accountRepository: AccountRepository?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = scene as? UIWindowScene else { return }

        do {
            let container = try ModelContainer(for: Account.self, Transaction.self)
            self.modelContainer = container

            let repository = AccountRepository(context: container.mainContext)

            try repository.seedAccountsIfNeeded()
            try repository.seedSecondUserIfNeeded()

            self.accountRepository = repository

        } catch {
            print("SwiftData kurulumu hatası: \(error)")
            return
        }

        guard let accountRepository = self.accountRepository else { return }

        let window = UIWindow(windowScene: windowScene)

        let dashboardViewModel = DashboardViewModel(accountRepository: accountRepository)
        let dashboardViewController = DashboardViewController(viewModel: dashboardViewModel)

        let navigationController = UINavigationController(rootViewController: dashboardViewController)

        dashboardViewController.onTransferTapped = { [weak navigationController] accountId in

            let transferViewModel = TransferViewModel(
                service: TransferService(),
                accountRepository: accountRepository
            )

            let transferViewController = TransferViewController(
                viewModel: transferViewModel,
                accountId: accountId
            )

            transferViewController.onHistoryTapped = { [weak navigationController] in

                let historyViewModel = TransactionHistoryViewModel(
                    accountRepository: accountRepository
                )

                let historyViewController = TransactionHistoryViewController(
                    viewModel: historyViewModel,
                    accountId: accountId
                )

                navigationController?.pushViewController(historyViewController, animated: true)
            }

            navigationController?.pushViewController(transferViewController, animated: true)
        }

        window.rootViewController = navigationController
        self.window = window
        window.makeKeyAndVisible()
    }
}
