//
//  UserViewController.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import Foundation
import UIKit

class UserViewController: UIViewController {
    
    private let viewModel: UserViewModel
    
    init(viewModel: UserViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil) // amac, tamamen initialize edilmemis bir nesnenin yanlislikla kullanilmasini onlemek
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView()
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.style = .large
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let userNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emailAddressLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let phoneNumberLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        setupView()
        bindViewModel()
        fetchUser()
    }
    
    private func setupView() {
        view.addSubview(activityIndicator)
        view.addSubview(nameLabel)
        view.addSubview(userNameLabel)
        view.addSubview(emailAddressLabel)
        view.addSubview(phoneNumberLabel)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            nameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nameLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 100),
            
            userNameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            userNameLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 50),
            
            emailAddressLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emailAddressLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 50),
            
            phoneNumberLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            phoneNumberLabel.topAnchor.constraint(equalTo: emailAddressLabel.bottomAnchor, constant: 50),
        ])
    }
    
    private func fetchUser() {
        Task {
            await viewModel.fetchUser()
        }
    }
    
    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }
    
    private func render(_ state: ViewState) {
        switch state {
        case .idle:
            activityIndicator.stopAnimating()
            break

        case .loading:
            activityIndicator.startAnimating()

        case .loaded(let user):
            activityIndicator.stopAnimating()
            
            nameLabel.text = user.name
            userNameLabel.text = user.username
            emailAddressLabel.text = user.email
            phoneNumberLabel.text = user.phone

        case .error(let message):
            activityIndicator.stopAnimating()
            showAlert(
                message: "Bir hata oluştu",
                cancelTitle: "Iptal et",
                retryTitle: "Tekrar dene",
                retryAction: { [weak self] in
                    self?.fetchUser()
                }
            )
            
            print(message)
        }
    }
}
