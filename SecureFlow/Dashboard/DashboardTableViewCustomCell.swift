//
//  DashboardTableViewCustomCell.swift
//  SecureFlow
//
//  Created by Faruk on 29.11.2026.
//

import UIKit
import Foundation

final class DashboardTableViewCustomCell: UITableViewCell {

    static let identifier = "DashboardTableViewCustomCell"

    // MARK: - UI Components

    private let walletImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "wallet.pass")
        imageView.tintColor = .systemBlue
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let accountTypeLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .label
        return label
    }()

    private let ibanLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        return label
    }()

    private let balanceTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .secondaryLabel
        label.text = "Kullanılabilir Bakiye"
        return label
    }()

    private let balanceLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .preferredFont(forTextStyle: .title2)
        label.textColor = .label
        return label
    }()

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup UI

    private func setupUI() {
        contentView.addSubview(walletImageView)
        contentView.addSubview(accountTypeLabel)
        contentView.addSubview(ibanLabel)
        contentView.addSubview(balanceTitleLabel)
        contentView.addSubview(balanceLabel)
        
        NSLayoutConstraint.activate([
            walletImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            walletImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            walletImageView.widthAnchor.constraint(equalToConstant: 40),
            walletImageView.heightAnchor.constraint(equalToConstant: 40),

            accountTypeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            accountTypeLabel.leadingAnchor.constraint(equalTo: walletImageView.trailingAnchor, constant: 12),
            accountTypeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            ibanLabel.topAnchor.constraint(equalTo: accountTypeLabel.bottomAnchor, constant: 4),
            ibanLabel.leadingAnchor.constraint(equalTo: accountTypeLabel.leadingAnchor),
            ibanLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            balanceTitleLabel.topAnchor.constraint(equalTo: ibanLabel.bottomAnchor, constant: 20),
            balanceTitleLabel.topAnchor.constraint(greaterThanOrEqualTo: walletImageView.bottomAnchor, constant: 16),
            balanceTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            balanceTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            balanceLabel.topAnchor.constraint(equalTo: balanceTitleLabel.bottomAnchor, constant: 4),
            balanceLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            balanceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            balanceLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    // MARK: - Configuration

    func configure(with account: Account) {

        switch account.accountType {
        case .checking:
            accountTypeLabel.text = "Vadesiz TL Hesabı"

        case .savings:
            accountTypeLabel.text = "Birikim Hesabı"
        }

        let iban = account.iban.filter { !$0.isWhitespace }

        ibanLabel.text = "\(iban.prefix(4)) •••• •••• \(iban.suffix(4))"

        balanceLabel.text = account.balance.formatted(
            .currency(code: "TRY")
                .locale(Locale(identifier: "tr_TR"))
        )
    }
}
