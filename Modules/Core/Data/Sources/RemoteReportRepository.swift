//
//  RemoteReportRepository.swift
//  Data
//

import Diagnostics
import Domain
import Foundation
import Networking
import Persistence

/// 오류 신고를 서버(`POST /v1/reports`)로 보내는 `ReportRepository` 구현.
///
/// 앱·기기 정보(`ReportDevice`)와 앱 언어를 붙여 보낸다. 성공하면 보낸 시각을 키-값 저장소에 남겨
/// 화면이 쿨다운을 판단하게 한다. 보고 규칙은 다른 Repository 와 같다. 신고 내용은 보고에 담지 않는다.
public struct RemoteReportRepository: ReportRepository {
    private let client: any APIProtocol
    private let settings: any KeyValueStore
    private let device: ReportDevice
    private let languages: any AppLanguageRepository
    private let now: @Sendable () -> Date
    private let reporter: any DiagnosticReporting

    public init(
        client: any APIProtocol,
        settings: any KeyValueStore,
        device: ReportDevice,
        languages: any AppLanguageRepository,
        now: @escaping @Sendable () -> Date,
        reporter: any DiagnosticReporting
    ) {
        self.client = client
        self.settings = settings
        self.device = device
        self.languages = languages
        self.now = now
        self.reporter = reporter
    }

    public func submit(_ draft: ReportDraft) async throws(ReportError) {
        let body = Components.Schemas.ReportIn(
            category: .init(draft.category),
            iso2: draft.iso2,
            body: draft.body,
            appVersion: device.appVersion,
            osVersion: device.osVersion,
            deviceModel: device.deviceModel,
            lang: .init(languages.currentLanguage())
        )
        let output: Operations.CreateReport.Output
        do {
            output = try await client.createReport(body: .json(body))
        } catch {
            reporter.reportNetworkFailure(error)
            throw .network
        }

        switch output {
        case .created:
            recordSent()
        case let .default(statusCode, response):
            throw failure(statusCode: statusCode, response: response)
        }
    }

    public func lastSentAt() -> Date? {
        do {
            return try settings.value(for: SettingKeys.lastReportSentAt)
        } catch {
            // 읽지 못하면 쿨다운 없이 보낼 수 있게 둔다. 서버와 Worker 가 횟수를 다시 막는다.
            reporter.reportPersistenceFailure(error)
            return nil
        }
    }

    private func recordSent() {
        do {
            try settings.setValue(now(), for: SettingKeys.lastReportSentAt)
        } catch {
            // 신고는 이미 갔다. 쿨다운만 빠지므로 보고만 한다.
            reporter.reportPersistenceFailure(error)
        }
    }

    private func failure(statusCode: Int, response: Components.Responses._Error) -> ReportError {
        if ServerErrorCode.isServerFailure(statusCode: statusCode) {
            return .server
        }
        let code = ServerErrorCode(response)
        if statusCode == StatusCode.tooManyRequests || code == .rateLimited {
            return .rateLimited
        }
        // 내용·기기 정보는 앱이 서버와 같은 규칙으로 맞추므로, 나머지 거절은 앱이 요청을 잘못 만들었거나
        // 고른 나라가 서버에서 비활성이 된 경우다. 내용 없이 코드만 보고한다.
        reporter.reportUnexpectedServerResponse(
            operationID: OperationID.createReport,
            statusCode: statusCode,
            serverCode: ServerErrorCode.rawCode(of: response)
        )
        return code == .validationFailed ? .invalid : .server
    }
}

private extension Components.Schemas.ReportCategory {
    init(_ category: ReportCategory) {
        switch category {
        case .appProblem:
            self = .appProblem
        case .wrongInfo:
            self = .wrongInfo
        }
    }
}

private enum OperationID {
    static let createReport = "createReport"
}

private enum StatusCode {
    static let tooManyRequests = 429
}

private enum SettingKeys {
    static let lastReportSentAt = SettingKey<Date?>(name: "lastReportSentAt", defaultValue: nil)
}
