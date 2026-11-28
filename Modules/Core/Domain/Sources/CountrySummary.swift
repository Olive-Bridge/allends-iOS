//
//  CountrySummary.swift
//  Domain
//

/// 세계 탭 목록의 한 행.
public struct CountrySummary: Sendable, Hashable {
    public let iso2: String
    public let continent: Continent

    public init(iso2: String, continent: Continent) {
        self.iso2 = iso2
        self.continent = continent
    }
}
