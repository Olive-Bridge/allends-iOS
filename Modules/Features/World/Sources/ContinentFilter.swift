//
//  ContinentFilter.swift
//  World
//

import CountryProfile
import Domain

/// 세계 탭의 대륙 탭. 전체 + 5대륙.
enum ContinentFilter: Hashable, CaseIterable {
    case all
    case continent(Continent)

    static var allCases: [ContinentFilter] {
        [.all] + Continent.allCases.map { .continent($0) }
    }

    var title: String {
        switch self {
        case .all: String(localized: "전체", bundle: .localizedModule)
        case let .continent(continent): continent.displayName
        }
    }

    /// 이 탭의 나라 수. 서버 나라 목록에서 센다.
    func countryCount(in countries: [CountrySummary]) -> Int {
        countries.count { includes($0) }
    }

    func includes(_ country: CountrySummary) -> Bool {
        switch self {
        case .all: true
        case let .continent(continent): country.continent == continent
        }
    }
}
