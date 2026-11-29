//
//  ReportError.swift
//  Domain
//

/// 오류 신고를 보내지 못한 이유.
public enum ReportError: Error, Equatable, Sendable {
    /// 서버가 내용을 받지 않았다(422). 앱 검증을 통과해도 서버 규칙(제어 문자, 없는 나라)에 걸릴 수 있다.
    case invalid
    /// 보낸 횟수가 많다(429). Worker 의 IP 제한이거나 서버의 하루 한도다.
    case rateLimited
    /// 네트워크 실패.
    case network
    /// 서버 5xx 이거나 예상 밖의 응답.
    case server
}
