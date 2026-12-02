//
//  WebLoadFailure.swift
//  Settings
//

import Foundation

/// 웹 페이지를 불러오지 못한 이유. 화면은 오프라인과 그 밖의 실패를 다른 상태 화면으로 보인다.
enum WebLoadFailure: Equatable {
    case offline
    case failed

    /// 탐색 오류를 분류한다. 새 탐색이 이전 탐색을 끊은 취소는 실패가 아니라 `nil` 이다.
    static func classify(_ error: any Error) -> WebLoadFailure? {
        let nsError = error as NSError
        guard nsError.domain == NSURLErrorDomain else {
            return .failed
        }
        if nsError.code == URLError.Code.cancelled.rawValue {
            return nil
        }
        if ErrorCode.offline.contains(nsError.code) {
            return .offline
        }
        return .failed
    }

    /// WKWebView 는 HTTP 4xx·5xx 를 탐색 실패로 보지 않으므로 응답 코드로 따로 거른다.
    static func classify(statusCode: Int) -> WebLoadFailure? {
        statusCode >= StatusCode.firstFailure ? .failed : nil
    }

    private enum ErrorCode {
        static let offline: Set<Int> = [
            URLError.Code.notConnectedToInternet.rawValue,
            URLError.Code.networkConnectionLost.rawValue,
            URLError.Code.dataNotAllowed.rawValue,
            URLError.Code.internationalRoamingOff.rawValue,
        ]
    }

    private enum StatusCode {
        static let firstFailure = 400
    }
}
