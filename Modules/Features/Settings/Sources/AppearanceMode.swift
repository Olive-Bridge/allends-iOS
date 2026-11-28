//
//  AppearanceMode.swift
//  Settings
//

/// 화면 모드. 지금은 선택 표시만 바꾸고 적용하지 않는다.
enum AppearanceMode: CaseIterable, Hashable {
    case system
    case light
    case dark

    var title: String {
        switch self {
        case .system: String(localized: "시스템", bundle: .module)
        case .light: String(localized: "라이트", bundle: .module)
        case .dark: String(localized: "다크", bundle: .module)
        }
    }
}
