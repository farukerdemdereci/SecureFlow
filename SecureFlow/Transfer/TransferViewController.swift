//
//  TransferViewController.swift
//  SecureFlow
//
//  Created by Faruk on 20.11.2026.
//

import Foundation
import UIKit

final class TransferViewController: UIViewController {

    private let viewModel: TransferViewModel
    private let accountId: Int
    private var savedRecipientIBAN: String?

    var onHistoryTapped: (() -> Void)?

    // MARK: - Initialization

    init(viewModel: TransferViewModel, accountId: Int) {
        self.viewModel = viewModel
        self.accountId = accountId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let balanceLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .preferredFont(forTextStyle: .title2)
        label.text = "Bakiye yükleniyor..."
        return label
    }()

    private let ibanTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Alıcı IBAN"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .allCharacters
        textField.autocorrectionType = .no
        return textField
    }()

    private let savedRecipientButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Kayıtlı Kullanıcı", for: .normal)
        button.isEnabled = false
        return button
    }()

    private let amountTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Tutar"
        textField.keyboardType = .decimalPad
        textField.borderStyle = .roundedRect
        return textField
    }()

    private let transferButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Para Gönder", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "Para Transferi"

        setupUI()
        setupActions()
        bindViewModel()
        configureSavedRecipient()

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Geçmiş",
            style: .plain,
            target: self,
            action: #selector(didTapHistory)
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshBalance()
    }

    // MARK: - UI Setup

    private func setupUI() {
        [activityIndicator, balanceLabel, ibanTextField, savedRecipientButton, amountTextField, transferButton]
            .forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            balanceLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            balanceLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),

            ibanTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            ibanTextField.topAnchor.constraint(equalTo: balanceLabel.bottomAnchor, constant: 24),
            ibanTextField.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            ibanTextField.heightAnchor.constraint(equalToConstant: 44),

            savedRecipientButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            savedRecipientButton.topAnchor.constraint(equalTo: ibanTextField.bottomAnchor, constant: 12),

            amountTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            amountTextField.topAnchor.constraint(equalTo: savedRecipientButton.bottomAnchor, constant: 16),
            amountTextField.widthAnchor.constraint(equalTo: ibanTextField.widthAnchor),
            amountTextField.heightAnchor.constraint(equalToConstant: 44),

            transferButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            transferButton.topAnchor.constraint(equalTo: amountTextField.bottomAnchor, constant: 24),
            transferButton.widthAnchor.constraint(equalTo: ibanTextField.widthAnchor),
            transferButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func setupActions() {
        transferButton.addTarget(self, action: #selector(didTapTransfer), for: .touchUpInside)
        savedRecipientButton.addTarget(self, action: #selector(didTapSavedRecipient), for: .touchUpInside)
    }

    // MARK: - Navigation

    @objc private func didTapHistory() {
        onHistoryTapped?()
    }

    // MARK: - Saved Recipient

    private func configureSavedRecipient() {
        do {
            guard let recipient = try viewModel.getSavedRecipient(forAccountId: accountId) else {
                savedRecipientButton.isEnabled = false
                return
            }

            savedRecipientIBAN = recipient.iban
            savedRecipientButton.setTitle("Kayıtlı Kullanıcı: User \(recipient.userId)", for: .normal)
            savedRecipientButton.isEnabled = true

        } catch {
            savedRecipientButton.isEnabled = false
            showRecipientAlert(error.localizedDescription)
        }
    }

    @objc private func didTapSavedRecipient() {
        ibanTextField.text = savedRecipientIBAN
    }

    private func showRecipientAlert(_ message: String) {
        let alert = UIAlertController(
            title: "Hata",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Tamam", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Balance

    private func formatBalance(_ balance: Decimal) -> String {
        balance.formatted(
            .currency(code: "TRY")
                .locale(Locale(identifier: "tr_TR"))
        )
    }

    private func refreshBalance() {
        do {
            guard let balance = try viewModel.fetchBalance(accountId: accountId) else {
                balanceLabel.text = "Hesap bulunamadı"
                return
            }

            balanceLabel.text = formatBalance(balance)

        } catch {
            balanceLabel.text = "Bakiye alınamadı"
        }
    }

    // MARK: - Transfer

    @objc private func didTapTransfer() {
        transferAmount()
    }

    private func transferAmount() {
        let iban = ibanTextField.text ?? ""

        guard let amount = Decimal(
            string: amountTextField.text ?? "",
            locale: Locale(identifier: "tr_TR")
        ) else {
            showRecipientAlert("Geçerli bir tutar giriniz.")
            return
        }

        Task {
            await viewModel.transferAmount(
                iban: iban,
                accountId: accountId,
                amount: amount
            )
        }
    }

    // MARK: - Binding

    private func bindViewModel() {
        viewModel.onTransferViewStateChange = { [weak self] state in
            self?.render(state)
        }
    }

    private func render(_ state: TransferViewState) {
        switch state {

        case .idle:
            activityIndicator.stopAnimating()

        case .loading:
            activityIndicator.startAnimating()
            transferButton.isEnabled = false

        case .sent(let transactionId, let remainingBalance):
            activityIndicator.stopAnimating()
            transferButton.isEnabled = true
            balanceLabel.text = formatBalance(remainingBalance)

            amountTextField.text = ""
            ibanTextField.text = ""

            let alert = UIAlertController(
                title: "Transfer Başarılı",
                message: """
                Para transferiniz tamamlandı.

                Güncel Bakiye: \(formatBalance(remainingBalance))
                İşlem No: \(transactionId)
                """,
                preferredStyle: .alert
            )

            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            present(alert, animated: true)

        case .error(let message):
            activityIndicator.stopAnimating()
            transferButton.isEnabled = true

            showRecipientAlert(message)
        }
    }
}
