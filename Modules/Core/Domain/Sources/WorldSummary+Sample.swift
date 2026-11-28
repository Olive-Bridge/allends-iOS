//
//  WorldSummary+Sample.swift
//  Domain
//

/// 서버 데이터의 대역이다. 기능 단계에서 지운다.
public extension WorldSummary {
    /// 시안은 세계 현황 수치를 `[API]` 로 비워 둔다. 아래 4개 수치는 자리표시다.
    /// 대륙별 나라 수는 시안 `World` 대지의 값이다.
    static let sample = WorldSummary(
        unreachedPopulation: UnreachedStat(percent: 42.1, part: 3_420_000_000, total: 8_120_000_000),
        unreachedPeoples: UnreachedStat(percent: 41.9, part: 7260, total: 17330),
        languagesWithoutResources: UnreachedStat(percent: 21.4, part: 1580, total: 7390),
        christianPercent: 31.2,
        countryCount: 197,
        continentCountryCounts: [
            .asia: 48,
            .africa: 54,
            .europe: 46,
            .americas: 35,
            .oceania: 14,
        ]
    )
}
