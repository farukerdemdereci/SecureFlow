//
//  ViewState.swift
//  SecureFlow
//
//  Created by Faruk on 16.11.2026.
//

import Foundation

enum ViewState {
    case idle
    case loading
    case loaded(User)
    case error(String)
}
