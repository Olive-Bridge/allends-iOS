//
//  AppearanceMode+Display.swift
//  Settings
//

import Domain

extension AppearanceMode {
    var title: String {
        switch self {
        case .system: String(localized: "시스템", bundle: .module)
        case .light: String(localized: "라이트", bundle: .module)
        case .dark: String(localized: "다크", bundle: .module)
        }
    }
}
