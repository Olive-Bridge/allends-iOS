//
//  WorldSummary.swift
//  Domain
//

/// 세계 탭 "세계 현황" 카드와 대륙별 나라 수.
public struct WorldSummary: Sendable, Hashable {
    public let unreachedPopulation: UnreachedStat
    public let unreachedPeoples: UnreachedStat
    /// 사역 자원(성경·예수 영화 등)이 없는 언어.
    public let languagesWithoutResources: UnreachedStat
    /// 세계 기독교인 비율(0~100).
    public let christianPercent: Double
    /// 전체 나라 수.
    public let countryCount: Int
    /// 대륙별 나라 수.
    public let continentCountryCounts: [Continent: Int]

    public init(
        unreachedPopulation: UnreachedStat,
        unreachedPeoples: UnreachedStat,
        languagesWithoutResources: UnreachedStat,
        christianPercent: Double,
        countryCount: Int,
        continentCountryCounts: [Continent: Int]
    ) {
        self.unreachedPopulation = unreachedPopulation
        self.unreachedPeoples = unreachedPeoples
        self.languagesWithoutResources = languagesWithoutResources
        self.christianPercent = christianPercent
        self.countryCount = countryCount
        self.continentCountryCounts = continentCountryCounts
    }
}
