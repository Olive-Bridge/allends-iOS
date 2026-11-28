//
//  WorldStats.swift
//  Domain
//

import Foundation

/// 세계 현황(`GET /v1/world`). Joshua Project 수치다.
public struct WorldStats: Hashable, Sendable {
    public let unreachedPopulation: PartOfTotal
    public let unreachedGroups: PartOfTotal
    public let languagesWithoutResources: PartOfTotal
    /// 기독교인 비율(0~100).
    public let christianPercent: Decimal
    /// 서버가 원천에서 받은 시각.
    public let fetchedAt: Date

    public init(
        unreachedPopulation: PartOfTotal,
        unreachedGroups: PartOfTotal,
        languagesWithoutResources: PartOfTotal,
        christianPercent: Decimal,
        fetchedAt: Date
    ) {
        self.unreachedPopulation = unreachedPopulation
        self.unreachedGroups = unreachedGroups
        self.languagesWithoutResources = languagesWithoutResources
        self.christianPercent = christianPercent
        self.fetchedAt = fetchedAt
    }
}
