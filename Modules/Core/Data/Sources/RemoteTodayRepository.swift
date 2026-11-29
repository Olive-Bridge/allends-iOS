//
//  RemoteTodayRepository.swift
//  Data
//

import Diagnostics
import Domain
import Networking
import Persistence

/// 서버(`GET /v1/today`)와 저장본으로 날짜별 나라를 주는 `TodayRepository` 구현.
///
/// 보고 규칙(나라·세계·설정 Repository 도 같다):
/// - 전송 실패는 `reportNetworkFailure(_:)`(취소·오프라인은 거른다) 후 `.unavailable`.
/// - 서버 5xx 는 서버 로그에 남으므로 보고하지 않고 `.unavailable`.
/// - 아는 서버 코드는 해당 case, 그 밖의 거절은 `reportUnexpectedServerResponse` 후 `.invalidData`.
/// - 저장본 읽기·쓰기 실패는 `SnapshotIO` 가 보고하고 삼킨다. 서버 결과는 저장 실패와 상관없이 돌려준다.
public struct RemoteTodayRepository: TodayRepository {
    private let client: any APIProtocol
    private let snapshots: SnapshotIO
    private let reporter: any DiagnosticReporting
    /// 같은 날짜를 겹쳐 부르면 한 번만 보낸다.
    private let inFlight = SingleFlight<LocalDate, TodayCountry, TodayError>()

    public init(
        client: any APIProtocol,
        store: any SnapshotStore,
        dateProvider: any CurrentDateProviding,
        reporter: any DiagnosticReporting
    ) {
        self.client = client
        snapshots = SnapshotIO(store: store, dateProvider: dateProvider, reporter: reporter)
        self.reporter = reporter
    }

    public func cachedCountry(on date: LocalDate) async -> TodayCountry? {
        await snapshots.read(TodayCountrySnapshot.self, key: SnapshotKey.today(date))?.payload.toDomain()
    }

    public func refreshCountry(on date: LocalDate) async throws(TodayError) -> TodayCountry {
        try await inFlight.run(date) { () async throws(TodayError) -> TodayCountry in
            try await fetchCountry(on: date)
        }
    }

    private func fetchCountry(on date: LocalDate) async throws(TodayError) -> TodayCountry {
        let output: Operations.GetToday.Output
        do {
            output = try await client.getToday(query: .init(date: date.string))
        } catch {
            // 전송 실패의 종류는 화면이 구분하지 않는다. 디코딩 실패도 생성 코드가 ClientError 로 던져 여기로 온다.
            reporter.reportNetworkFailure(error)
            throw .unavailable
        }

        switch output {
        case let .ok(ok):
            let country: TodayCountry
            do throws(TodayError) {
                country = switch ok.body {
                case let .json(body):
                    try body.toDomain()
                }
            } catch {
                // 서버 로그에는 200 으로 남아 앱만 알 수 있으므로 보고한다.
                reporter.reportMappingFailure(operationID: OperationID.getToday)
                throw error
            }
            await snapshots.write(TodayCountrySnapshot(country), key: SnapshotKey.today(date))
            return country
        case let .default(statusCode, response):
            throw rejection(statusCode: statusCode, response: response)
        }
    }

    private func rejection(statusCode: Int, response: Components.Responses._Error) -> TodayError {
        if ServerErrorCode.isServerFailure(statusCode: statusCode) {
            return .unavailable
        }
        switch ServerErrorCode(response) {
        case .dateOutOfRange:
            return .dateOutOfRange
        case .rotationNotStarted:
            return .rotationNotStarted
        default:
            reporter.reportUnexpectedServerResponse(
                operationID: OperationID.getToday,
                statusCode: statusCode,
                serverCode: ServerErrorCode.rawCode(of: response)
            )
            return .invalidData
        }
    }
}

private enum OperationID {
    static let getToday = "getToday"
}
