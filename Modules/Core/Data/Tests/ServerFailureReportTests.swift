//
//  ServerFailureReportTests.swift
//  DataTests
//

@testable import Data
import Diagnostics
import DiagnosticsTesting
import Testing

@Suite("reportUnexpectedServerResponse")
struct ServerFailureReportTests {
    @Test("operation·상태 코드·서버 코드를 요약해 보고한다")
    func reportUnexpectedServerResponse_reportsSummary() {
        let reporter = SpyDiagnosticReporter()

        reporter.reportUnexpectedServerResponse(
            operationID: "getCountry",
            statusCode: 422,
            serverCode: "VALIDATION_FAILED"
        )

        #expect(reporter.reported == [DiagnosticFailure(
            operationID: "getCountry",
            errorType: "ServerError",
            errorCode: 422,
            summary: "ServerError(422 VALIDATION_FAILED)",
            requestID: nil
        )])
    }
}
