//
//  Continent+Display.swift
//  CountryProfile
//

import Domain

public extension Continent {
    /// 화면에 보이는 대륙 이름(유엔 M49).
    nonisolated var displayName: String {
        switch self {
        case .asia: String(localized: "아시아", bundle: .localizedModule)
        case .africa: String(localized: "아프리카", bundle: .localizedModule)
        case .europe: String(localized: "유럽", bundle: .localizedModule)
        case .americas: String(localized: "아메리카", bundle: .localizedModule)
        case .oceania: String(localized: "오세아니아", bundle: .localizedModule)
        }
    }
}
