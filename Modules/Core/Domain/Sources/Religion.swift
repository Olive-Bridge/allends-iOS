//
//  Religion.swift
//  Domain
//

/// 종교 구분(Joshua Project 분류를 서버가 줄인 값).
public enum Religion: String, CaseIterable, Hashable, Sendable {
    case christianity
    case islam
    case buddhism
    case hinduism
    case ethnic
    case nonreligious
    case other
    /// 원천에 값이 없을 때.
    case unknown
}
