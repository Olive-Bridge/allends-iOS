//
//  ContinentProgress.swift
//  Domain
//

/// 한 대륙에서 기도한 나라 수와 아직 기도하지 않은 나라.
public struct ContinentProgress: Sendable, Hashable {
    /// 대륙을 모르는 나라의 묶음이면 `nil`.
    public let continent: Continent?
    /// 이 대륙의 전체 나라 수.
    public let totalCount: Int
    /// 아직 기도하지 않은 나라. 순서는 나라 목록을 따른다.
    public let remainingISO2s: [String]

    public init(continent: Continent?, totalCount: Int, remainingISO2s: [String]) {
        self.continent = continent
        self.totalCount = totalCount
        self.remainingISO2s = remainingISO2s
    }

    /// 기도한 나라 수.
    public var prayedCount: Int {
        totalCount - remainingISO2s.count
    }
}
