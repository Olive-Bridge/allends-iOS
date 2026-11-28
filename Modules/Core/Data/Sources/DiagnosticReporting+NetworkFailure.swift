//
//  DiagnosticReporting+NetworkFailure.swift
//  Data
//

import Diagnostics
import Networking

extension DiagnosticReporting {
    /// 생성 클라이언트가 던진 에러를 `NetworkFailure` 로 판정해, 서버가 볼 수 없는 에러만 보고한다.
    ///
    /// Repository 의 생성 클라이언트 호출 `catch` 에서 부른다. 결과를 기다리지 않는다.
    /// 취소와 오프라인류는 `isReportable` 이 거른다.
    func reportNetworkFailure(_ error: any Error) {
        let failure = NetworkFailure.describe(error)
        guard failure.isReportable else {
            return
        }
        report(DiagnosticFailure(
            operationID: failure.operationID,
            errorType: failure.errorType,
            errorCode: failure.errorCode,
            summary: failure.summary,
            requestID: failure.requestID
        ))
    }

    /// 앱이 예상하지 못한 4xx 서버 응답을 보고한다.
    ///
    /// 서버 에러 응답은 서버 로그에 남으므로 보고하지 않는 것이 원칙이다. 예상 밖 4xx 는 앱이 요청을 잘못 만든
    /// 것이라(서버 쪽에서는 정상 거절) 클라이언트에서만 알 수 있어 예외로 보고한다. 5xx 와 아는 코드는 보고하지 않는다.
    ///
    /// - Parameter serverCode: 응답 본문의 `error.code`. 서버가 정한 짧은 코드라 URL 이 들어가지 않는다.
    func reportUnexpectedServerResponse(operationID: String, statusCode: Int, serverCode: String?) {
        report(DiagnosticFailure(
            operationID: operationID,
            errorType: ServerErrorReport.errorType,
            errorCode: statusCode,
            summary: "\(ServerErrorReport.errorType)(\(statusCode) \(serverCode ?? ServerErrorReport.missingCode))",
            requestID: nil
        ))
    }

    /// 200 응답을 도메인으로 바꾸지 못했음을 보고한다(비율·주소·날짜·언어 형식).
    ///
    /// 서버 로그에는 성공으로 남으므로 앱만 알 수 있다. 본문에는 사용자와 무관한 공개 데이터만 있지만,
    /// 어떤 값이 문제였는지는 담지 않는다(operation 으로 묶어 원인 파악은 응답을 다시 받아 한다).
    func reportMappingFailure(operationID: String) {
        report(DiagnosticFailure(
            operationID: operationID,
            errorType: MappingReport.errorType,
            errorCode: nil,
            summary: MappingReport.errorType,
            requestID: nil
        ))
    }
}

private enum MappingReport {
    static let errorType = "MappingError"
}

private enum ServerErrorReport {
    static let errorType = "ServerError"
    static let missingCode = "-"
}
