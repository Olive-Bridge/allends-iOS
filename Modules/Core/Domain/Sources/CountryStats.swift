//
//  CountryStats.swift
//  Domain
//

import Foundation

/// 나라의 Joshua Project 수치. 약관상 기기에 며칠 치만 둔다.
public struct CountryStats: Hashable, Sendable {
    public let population: Int
    public let unreachedPopulation: PartOfTotal
    public let unreachedGroups: PartOfTotal
    public let primaryReligion: Religion
    /// 종교 비율(서버가 정한 순서).
    public let religions: [ReligionShare]
    /// 서버가 원천에서 받은 시각.
    public let fetchedAt: Date

    public init(
        population: Int,
        unreachedPopulation: PartOfTotal,
        unreachedGroups: PartOfTotal,
        primaryReligion: Religion,
        religions: [ReligionShare],
        fetchedAt: Date
    ) {
        self.population = population
        self.unreachedPopulation = unreachedPopulation
        self.unreachedGroups = unreachedGroups
        self.primaryReligion = primaryReligion
        self.religions = religions
        self.fetchedAt = fetchedAt
    }
}
