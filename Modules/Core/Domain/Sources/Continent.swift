//
//  Continent.swift
//  Domain
//

/// 유엔 M49 기준 5개 대륙. 화면에 보이는 이름은 피처가 맡는다.
public enum Continent: String, CaseIterable, Sendable, Hashable {
    case asia
    case africa
    case europe
    case americas
    case oceania
}
