//
//  CountrySummarySnapshot.swift
//  Data
//

import Domain

/// `CountrySummary` 의 저장 형식.
struct CountrySummarySnapshot: Codable, Sendable {
    let iso2: String
    let m49Region: String
    let m49Subregion: String

    init(_ summary: CountrySummary) {
        iso2 = summary.iso2
        m49Region = summary.m49Region
        m49Subregion = summary.m49Subregion
    }

    func toDomain() -> CountrySummary {
        CountrySummary(iso2: iso2, m49Region: m49Region, m49Subregion: m49Subregion)
    }
}
