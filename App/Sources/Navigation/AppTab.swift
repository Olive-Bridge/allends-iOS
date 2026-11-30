//
//  AppTab.swift
//  AllEnds
//

import DesignSystem
import SwiftUI

/// 앱의 최상위 탭. 탭을 추가하면 case 와 `TabRootView` 의 루트 화면을 함께 늘린다.
///
/// 순서는 기획서의 하단 탭 순서(오늘 · 세계 · 나의 기도 · 설정)이고, `allCases` 순서대로 그린다.
enum AppTab: Hashable, CaseIterable, Identifiable {
    case today
    case world
    case myPrayer
    case settings

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .today: String(localized: "오늘", bundle: .localizedMain)
        case .world: String(localized: "세계 현황", bundle: .localizedMain)
        case .myPrayer: String(localized: "나의 기도", bundle: .localizedMain)
        case .settings: String(localized: "설정", bundle: .localizedMain)
        }
    }

    var icon: AppIcon {
        switch self {
        case .today: .today
        case .world: .world
        case .myPrayer: .myPrayer
        case .settings: .settings
        }
    }
}
