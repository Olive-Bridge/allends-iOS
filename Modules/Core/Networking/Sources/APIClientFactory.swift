//
//  APIClientFactory.swift
//  Networking
//

import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

/// 생성된 `Client` 에 미들웨어를 붙여 조립한다. App 만 호출한다.
///
/// 미들웨어는 앞쪽이 바깥쪽이다: RequestID → Logging → Retry → transport.
/// RequestID 가 가장 바깥이라 Logging 이 ID 를 보고, 재시도는 같은 ID 를 공유한다.
///
/// AllEnds 공개 API 는 인증이 없어서 토큰을 붙이는 미들웨어가 없다(기획서 "서버와 데이터 구조").
public enum APIClientFactory {
    /// 앱 수명 동안 하나만 만들어 쓰는 세션. `URLSession.shared` 는 설정을 바꿀 수 없다.
    public static func makeSession() -> URLSession {
        URLSession(configuration: NetworkDefaults.makeSessionConfiguration())
    }

    /// - Parameters:
    ///   - logSubsystem: 요청 로그의 subsystem. 보통 앱의 번들 ID.
    ///   - activityObserver: 요청이 끝날 때마다 요약을 받는다.
    public static func make(
        baseURL: URL,
        session: URLSession,
        logSubsystem: String,
        activityObserver: any NetworkActivityObserving
    ) -> any APIProtocol {
        Client(
            serverURL: baseURL,
            // 서버의 date-time 은 마이크로초를 붙인다. 기본 변환기는 소수 초를 읽지 못한다.
            configuration: Configuration(dateTranscoder: FlexibleISO8601DateTranscoder()),
            transport: URLSessionTransport(configuration: .init(session: session)),
            middlewares: [
                RequestIDMiddleware(),
                LoggingMiddleware(subsystem: logSubsystem, observer: activityObserver),
                RetryMiddleware(maxRetries: NetworkDefaults.maxRetries, baseDelay: NetworkDefaults.retryBaseDelay),
            ]
        )
    }
}
