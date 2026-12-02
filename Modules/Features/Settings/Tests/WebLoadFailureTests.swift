//
//  WebLoadFailureTests.swift
//  SettingsTests
//

import Foundation
@testable import Settings
import Testing

@Suite("WebLoadFailure")
struct WebLoadFailureTests {
    @Test("취소는 실패로 보지 않는다")
    func cancelled_isIgnored() {
        #expect(WebLoadFailure.classify(URLError(.cancelled)) == nil)
    }

    @Test("연결이 없으면 오프라인이다", arguments: [
        URLError.Code.notConnectedToInternet,
        .networkConnectionLost,
        .dataNotAllowed,
        .internationalRoamingOff,
    ])
    func offlineCodes_areOffline(code: URLError.Code) {
        #expect(WebLoadFailure.classify(URLError(code)) == .offline)
    }

    @Test("그 밖의 오류는 실패다", arguments: [
        URLError(.timedOut) as any Error,
        URLError(.badServerResponse),
        NSError(domain: "WebKitErrorDomain", code: 102),
    ])
    func otherErrors_areFailed(error: any Error) {
        #expect(WebLoadFailure.classify(error) == .failed)
    }

    @Test("400 미만 응답은 실패가 아니다", arguments: [200, 304])
    func successStatus_isNil(statusCode: Int) {
        #expect(WebLoadFailure.classify(statusCode: statusCode) == nil)
    }

    @Test("400 이상 응답은 실패다", arguments: [404, 500])
    func errorStatus_isFailed(statusCode: Int) {
        #expect(WebLoadFailure.classify(statusCode: statusCode) == .failed)
    }
}
