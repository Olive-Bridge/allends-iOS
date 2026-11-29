//
//  Continent.swift
//  Domain
//

/// 유엔 M49 기준 5개 대륙. 화면에 보이는 이름은 피처가 맡는다.
///
/// 서버는 대륙을 M49 지역의 snake_case 키(`m49Region`, 예: `asia`)로 준다. 원시값이 그 키다.
public enum Continent: String, CaseIterable, Sendable, Hashable {
    case asia
    case africa
    case europe
    case americas
    case oceania
}

public extension CountrySummary {
    /// M49 지역 키에 맞는 대륙. 모르는 이름이면 `nil`.
    var continent: Continent? {
        Continent(rawValue: m49Region)
    }
}

public extension CountryDetail {
    /// M49 지역 키에 맞는 대륙. 모르는 이름이면 `nil`.
    var continent: Continent? {
        Continent(rawValue: m49Region)
    }
}
