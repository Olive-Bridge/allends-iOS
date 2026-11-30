//
//  AppTextSize+Display.swift
//  Settings
//

import Domain

extension AppTextSize {
    var title: String {
        switch self {
        case .system: String(localized: "시스템", bundle: .localizedModule)
        case .small: String(localized: "작게", bundle: .localizedModule)
        case .standard: String(localized: "보통", bundle: .localizedModule)
        case .large: String(localized: "크게", bundle: .localizedModule)
        }
    }
}
