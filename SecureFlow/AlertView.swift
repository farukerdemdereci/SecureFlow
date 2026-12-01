//
//  AlertView.swift
//  SecureFlow
//
//  Created by Faruk on 19.11.2026.
//

import UIKit

extension UIViewController {
    func showAlert(
        title: String = "Error",
        message: String,
        cancelTitle: String,
        retryTitle: String,
        retryAction: (() -> Void)? = nil
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        if let retryAction {
            alert.addAction(
                UIAlertAction(
                    title: "Retry",
                    style: .default,
                    handler: { _ in
                        retryAction()
                    }
                )
            )
            
            alert.addAction(
                UIAlertAction(
                    title: "Cancel",
                    style: .cancel
                )
            )
        } else {
            alert.addAction(
                UIAlertAction(
                    title: "OK",
                    style: .default
                )
            )
        }
        present(alert, animated: true)
    }
}
