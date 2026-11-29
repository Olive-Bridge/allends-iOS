//
//  ServerErrorCode.swift
//  Data
//

import Networking

/// 서버 에러 본문(`{"error":{"code","message"}}`)의 `code` 중 앱이 아는 값.
///
/// 서버 `app` 의 에러 코드와 같은 문자열이다. 서버에 코드가 늘어도 여기 없으면 `nil` 로 해석되어
/// Repository 가 상태 코드로 판단한다.
enum ServerErrorCode: String, Sendable {
    /// `/v1/today` 의 날짜가 UTC 오늘 ±허용 범위 밖(400).
    case dateOutOfRange = "DATE_OUT_OF_RANGE"
    /// 파라미터 형식 오류(400 또는 422).
    case validationFailed = "VALIDATION_FAILED"
    /// 나라 순환이 아직 시작되지 않음(404).
    case rotationNotStarted = "ROTATION_NOT_STARTED"
    /// 순환 준비 안 됨(503).
    case rotationNotReady = "ROTATION_NOT_READY"
    /// 없는 나라(404).
    case countryNotFound = "COUNTRY_NOT_FOUND"
    /// 세계 현황 원천과 캐시가 모두 없음(503).
    case upstreamUnavailable = "UPSTREAM_UNAVAILABLE"
    /// 오류 신고를 너무 많이 보냄(429). Worker 의 IP 제한도 같은 코드를 쓴다.
    case rateLimited = "RATE_LIMITED"
    /// 서버 내부 오류(500).
    case internalError = "INTERNAL_ERROR"

    /// 서버 쪽 실패(5xx)인지. 다시 시도하면 될 수 있어 `unavailable` 로 다루고 보고하지 않는다.
    static func isServerFailure(statusCode: Int) -> Bool {
        statusCode >= StatusCode.serverErrorMinimum
    }

    /// 에러 응답 본문의 코드. 모르는 코드면 `nil`.
    init?(_ response: Components.Responses._Error) {
        self.init(rawValue: Self.rawCode(of: response))
    }

    /// 에러 응답 본문의 코드 문자열(모르는 코드 포함). 보고 요약에 쓴다.
    static func rawCode(of response: Components.Responses._Error) -> String {
        switch response.body {
        case let .json(body):
            body.error.code
        }
    }
}

private enum StatusCode {
    static let serverErrorMinimum = 500
}
