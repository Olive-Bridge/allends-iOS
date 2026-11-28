//
//  WorldStats+Sample.swift
//  Domain
//

import Foundation

/// 서버 데이터의 대역이다. 기능 단계에서 지운다.
public extension WorldStats {
    /// 시안은 세계 현황 수치를 `[API]` 로 비워 둔다. 아래 수치는 자리표시다.
    static let sample = WorldStats(
        unreachedPopulation: PartOfTotal(
            part: 3_420_000_000,
            total: 8_120_000_000,
            percent: Decimal(string: "42.1") ?? 0
        ),
        unreachedGroups: PartOfTotal(part: 7260, total: 17330, percent: Decimal(string: "41.9") ?? 0),
        languagesWithoutResources: PartOfTotal(part: 1580, total: 7390, percent: Decimal(string: "21.4") ?? 0),
        christianPercent: Decimal(string: "31.2") ?? 0,
        fetchedAt: SampleDate.make(year: 2026, month: 11, day: 26)
    )
}
