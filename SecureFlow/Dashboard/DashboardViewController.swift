//
//  DashboardViewController.swift
//  SecureFlow
//
//  Created by Faruk on 29.11.2026.
//

import Foundation
import UIKit

final class DashboardViewController: UIViewController {

    private let viewModel: DashboardViewModel
    private var accounts: [Account] = []
    private var currentUserId = 1

    var onTransferTapped: ((Int) -> Void)?

    // MARK: - UI

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 140
        return tableView
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    // MARK: - Initialization

    init(viewModel: DashboardViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "Hesaplarım"

        setupUI()
        setupUserMenu()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadAccounts(userId: currentUserId)
    }

    // MARK: - Setup UI

    private func setupUI() {
        tableView.dataSource = self
        tableView.delegate = self

        tableView.register(
            DashboardTableViewCustomCell.self,
            forCellReuseIdentifier: DashboardTableViewCustomCell.identifier
        )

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

    // MARK: - User Menu

    private func setupUserMenu() {
        let user1 = UIAction(
            title: "User 1",
            state: currentUserId == 1 ? .on : .off
        ) { [weak self] _ in
            self?.switchUser(to: 1)
        }

        let user2 = UIAction(
            title: "User 2",
            state: currentUserId == 2 ? .on : .off
        ) { [weak self] _ in
            self?.switchUser(to: 2)
        }

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "User \(currentUserId)",
            menu: UIMenu(children: [user1, user2])
        )
    }

    private func switchUser(to userId: Int) {
        guard currentUserId != userId else { return }

        currentUserId = userId
        accounts = []
        tableView.reloadData()

        setupUserMenu()
        viewModel.loadAccounts(userId: currentUserId)
    }

    // MARK: - Binding

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }

            switch state {
            case .idle:
                break

            case .loading:
                self.activityIndicator.startAnimating()

            case .loaded(let accounts):
                self.activityIndicator.stopAnimating()
                self.accounts = accounts
                self.tableView.reloadData()

            case .error(let message):
                self.activityIndicator.stopAnimating()

                let alert = UIAlertController(
                    title: "Hata",
                    message: message,
                    preferredStyle: .alert
                )

                alert.addAction(UIAlertAction(title: "Tamam", style: .default))
                self.present(alert, animated: true)
            }
        }
    }
}

// MARK: - UITableView

extension DashboardViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        accounts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: DashboardTableViewCustomCell.identifier,
            for: indexPath
        ) as? DashboardTableViewCustomCell else {
            return UITableViewCell()
        }

        cell.configure(with: accounts[indexPath.row])
        cell.accessoryType = .disclosureIndicator

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedAccount = accounts[indexPath.row]
        onTransferTapped?(selectedAccount.id)
    }
}
