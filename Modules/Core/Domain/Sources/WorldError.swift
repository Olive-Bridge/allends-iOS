//
//  WorldError.swift
//  Domain
//

/// 세계 현황을 받지 못한 이유.
public enum WorldError: Error, Equatable, Sendable {
    /// 네트워크 실패, 서버 5xx(원천과 캐시가 모두 없을 때 포함).
    case unavailable
    /// 응답을 해석할 수 없거나 예상 밖의 거절.
    case invalidData
}
