//
//  Religion+Display.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

extension Religion {
    /// 화면에 보이는 종교 이름.
    nonisolated var displayName: String {
        switch self {
        case .christianity: String(localized: "기독교", bundle: .localizedModule)
        case .islam: String(localized: "이슬람", bundle: .localizedModule)
        case .buddhism: String(localized: "불교", bundle: .localizedModule)
        case .hinduism: String(localized: "힌두교", bundle: .localizedModule)
        case .ethnic: String(localized: "민족 종교", bundle: .localizedModule)
        case .nonreligious: String(localized: "무종교", bundle: .localizedModule)
        case .other: String(localized: "기타", bundle: .localizedModule)
        case .unknown: String(localized: "미상", bundle: .localizedModule)
        }
    }

    /// 막대와 범례의 칸 색. 모든 나라에서 같은 색이다.
    var colorToken: KeyPath<ColorTokens, Color> {
        switch self {
        case .christianity: \.religionChristianity
        case .islam: \.religionIslam
        case .buddhism: \.religionBuddhism
        case .hinduism: \.religionHinduism
        case .ethnic: \.religionEthnic
        case .nonreligious: \.religionNonReligious
        case .other: \.religionOther
        case .unknown: \.religionUnknown
        }
    }
}
