//
//  PrayedCountriesTab.swift
//  MyPrayer
//

/// 나라별 기도 화면의 두 목록.
enum PrayedCountriesTab: CaseIterable, Hashable {
    /// 한 번이라도 기도한 나라.
    case prayed
    /// 아직 기도하지 않은 나라.
    case remaining

    /// 나라 수를 붙인 탭 이름.
    func title(count: Int) -> String {
        switch self {
        case .prayed: String(localized: "기도한 나라 \(count)", bundle: .localizedModule)
        case .remaining: String(localized: "아직 \(count)", bundle: .localizedModule)
        }
    }
}
