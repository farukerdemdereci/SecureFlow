//
//  DashboardViewState.swift
//  SecureFlow
//
//  Created by Faruk on 28.11.2026.
//

import Foundation

enum DashboardViewState {
    case idle
    case loading
    case loaded([Account])
    case error(String)
}
