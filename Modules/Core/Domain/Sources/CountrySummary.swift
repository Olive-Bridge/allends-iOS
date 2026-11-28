//
//  CountrySummary.swift
//  Domain
//

/// 나라 목록의 한 항목(`GET /v1/countries`). 나라 이름은 앱이 지역화한다.
public struct CountrySummary: Hashable, Sendable {
    /// ISO 3166-1 alpha-2(대문자).
    public let iso2: String
    /// UN M49 지역 이름(영문).
    public let m49Region: String
    /// UN M49 하위 지역 이름(영문).
    public let m49Subregion: String

    public init(iso2: String, m49Region: String, m49Subregion: String) {
        self.iso2 = iso2
        self.m49Region = m49Region
        self.m49Subregion = m49Subregion
    }
}
