//
//  ConfigError.swift
//  Domain
//

/// 원격 설정을 받지 못한 이유.
public enum ConfigError: Error, Equatable, Sendable {
    /// 네트워크 실패, 서버 5xx.
    case unavailable
    /// 응답을 해석할 수 없거나(버전·주소 형식) 예상 밖의 거절.
    case invalidData
}
