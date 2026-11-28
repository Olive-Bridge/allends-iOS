//
//  CountryError.swift
//  Domain
//

/// 나라 목록·상세를 받지 못한 이유.
public enum CountryError: Error, Equatable, Sendable {
    /// 네트워크 실패, 서버 5xx.
    case unavailable
    /// 응답을 해석할 수 없거나 예상 밖의 거절.
    case invalidData
    /// 없는 나라.
    case notFound
}
