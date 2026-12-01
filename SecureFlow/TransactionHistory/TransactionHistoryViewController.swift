//
//  TransactionHistoryViewController.swift
//  SecureFlow
//
//  Created by Faruk on 30.11.2026.
//

import Foundation
import UIKit

final class TransactionHistoryViewController: UIViewController {

    private let viewModel: TransactionHistoryViewModel
    private let accountId: Int
    private var transactions: [Transaction] = []

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "dd MMM HH:mm"
        return formatter
    }()

    // MARK: - UI

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.rowHeight = 76
        return tableView
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    // MARK: - Initialization

    init(viewModel: TransactionHistoryViewModel, accountId: Int) {
        self.viewModel = viewModel
        self.accountId = accountId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "İşlem Geçmişi"

        setupUI()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadTransactions(accountId: accountId)
    }

    // MARK: - UI Setup

    private func setupUI() {
        tableView.dataSource = self

        view.addSubview(tableView)
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    // MARK: - Binding

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }

    private func render(_ state: TransactionHistoryViewState) {
        switch state {
        case .idle:
            break

        case .loading:
            activityIndicator.startAnimating()

        case .loaded(let transactions):
            activityIndicator.stopAnimating()
            self.transactions = transactions

            if transactions.isEmpty {
                let label = UILabel()
                label.text = "Henüz işlem bulunmuyor."
                label.textAlignment = .center
                label.textColor = .secondaryLabel
                tableView.backgroundView = label
            } else {
                tableView.backgroundView = nil
            }

            tableView.reloadData()

        case .error(let message):
            activityIndicator.stopAnimating()

            let alert = UIAlertController(
                title: "Hata",
                message: message,
                preferredStyle: .alert
            )

            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            present(alert, animated: true)
        }
    }
}

// MARK: - UITableViewDataSource

extension TransactionHistoryViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        transactions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionCell")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "TransactionCell")

        let transaction = transactions[indexPath.row]
        let isIncoming = transaction.type == .incoming

        // Title
        cell.textLabel?.text = isIncoming ? "Gelen Transfer" : "Giden Transfer"
        cell.textLabel?.font = .preferredFont(forTextStyle: .body)

        // Date & IBAN
        let date = Self.dateFormatter.string(from: transaction.date)
        let iban = String(transaction.counterpartyIBAN.suffix(4))

        cell.detailTextLabel?.text = "\(date) · ••••\(iban)"
        cell.detailTextLabel?.font = .systemFont(ofSize: 12)
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.detailTextLabel?.numberOfLines = 1

        // Amount
        let amountLabel = UILabel()
        amountLabel.font = .preferredFont(forTextStyle: .headline)
        amountLabel.textColor = isIncoming ? .systemGreen : .systemRed

        let formattedAmount = transaction.amount.formatted(
            .currency(code: "TRY").locale(Locale(identifier: "tr_TR"))
        )

        amountLabel.text = "\(isIncoming ? "+" : "-")\(formattedAmount)"
        amountLabel.sizeToFit()

        cell.accessoryView = amountLabel
        cell.selectionStyle = .none

        return cell
    }
}
