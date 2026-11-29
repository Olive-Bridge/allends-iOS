//
//  PrayedCountrySort.swift
//  MyPrayer
//

import Domain

/// 기도한 나라 정렬 기준.
enum PrayedCountrySort: CaseIterable, Hashable {
    /// 마지막 기도가 최근인 순.
    case recent
    /// 기도 횟수가 많은 순. 같으면 최근 순.
    case count

    var title: String {
        switch self {
        case .recent: String(localized: "최신순", bundle: .localizedModule)
        case .count: String(localized: "횟수순", bundle: .localizedModule)
        }
    }

    func sorted(_ records: [PrayedCountry]) -> [PrayedCountry] {
        switch self {
        case .recent:
            records.sorted { $0.lastPrayedAt > $1.lastPrayedAt }
        case .count:
            records.sorted { lhs, rhs in
                lhs.count != rhs.count ? lhs.count > rhs.count : lhs.lastPrayedAt > rhs.lastPrayedAt
            }
        }
    }
}
