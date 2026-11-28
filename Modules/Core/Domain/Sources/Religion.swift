//
//  Religion.swift
//  Domain
//

/// Joshua Project 의 종교 구분. 원시값은 서버 스키마의 값과 같다.
public enum Religion: String, CaseIterable, Sendable, Hashable {
    case christianity
    case islam
    case buddhism
    case hinduism
    case ethnic
    case nonReligious = "nonreligious"
    case other
    case unknown
}
