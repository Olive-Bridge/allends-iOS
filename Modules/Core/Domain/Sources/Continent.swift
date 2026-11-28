//
//  Continent.swift
//  Domain
//

/// 유엔 M49 기준 5개 대륙. 화면에 보이는 이름은 피처가 맡는다.
///
/// 서버는 대륙을 M49 영문 지역 이름(`m49Region`)으로 준다. 원시값이 그 이름이다.
public enum Continent: String, CaseIterable, Sendable, Hashable {
    case asia = "Asia"
    case africa = "Africa"
    case europe = "Europe"
    case americas = "Americas"
    case oceania = "Oceania"
}

public extension CountrySummary {
    /// M49 지역 이름에 맞는 대륙. 모르는 이름이면 `nil`.
    var continent: Continent? {
        Continent(rawValue: m49Region)
    }
}

public extension CountryDetail {
    /// M49 지역 이름에 맞는 대륙. 모르는 이름이면 `nil`.
    var continent: Continent? {
        Continent(rawValue: m49Region)
    }
}
