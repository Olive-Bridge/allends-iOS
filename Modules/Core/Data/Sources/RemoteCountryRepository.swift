//
//  RemoteCountryRepository.swift
//  Data
//

import Diagnostics
import Domain
import Networking
import Persistence

/// 서버(`GET /v1/countries`, `GET /v1/countries/{iso2}`)와 저장본으로 나라 목록·상세를 주는 `CountryRepository` 구현.
///
/// 보고 규칙은 `RemoteTodayRepository` 와 같다. 상세 저장본은 언어별로 따로 둔다.
public struct RemoteCountryRepository: CountryRepository {
    private let client: any APIProtocol
    private let snapshots: SnapshotIO
    private let reporter: any DiagnosticReporting
    /// 같은 나라·언어의 상세를 겹쳐 부르면 한 번만 보낸다.
    private let detailInFlight = SingleFlight<DetailKey, CountryDetail, CountryError>()
    /// 나라 목록을 겹쳐 부르면 한 번만 보낸다(세계 탭과 오류 신고의 나라 고르기).
    private let listInFlight = SingleFlight<ListKey, [CountrySummary], CountryError>()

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

    public func cachedCountries() async -> [CountrySummary]? {
        await snapshots.read([CountrySummarySnapshot].self, key: SnapshotKey.countryList)?.payload.map { $0.toDomain() }
    }

    public func refreshCountries() async throws(CountryError) -> [CountrySummary] {
        try await listInFlight.run(ListKey()) { () async throws(CountryError) -> [CountrySummary] in
            try await fetchCountries()
        }
    }

    private func fetchCountries() async throws(CountryError) -> [CountrySummary] {
        let output: Operations.ListCountries.Output
        do {
            output = try await client.listCountries()
        } catch {
            reporter.reportNetworkFailure(error)
            throw .unavailable
        }

        switch output {
        case let .ok(ok):
            let countries: [CountrySummary] = switch ok.body {
            case let .json(body):
                body.countries.map { $0.toDomain() }
            }
            await snapshots.write(countries.map(CountrySummarySnapshot.init), key: SnapshotKey.countryList)
            return countries
        case let .default(statusCode, response):
            throw rejection(operationID: OperationID.listCountries, statusCode: statusCode, response: response)
        }
    }

    public func cachedDetail(iso2: String, language: AppLanguage) async -> CountryDetail? {
        guard let key = SnapshotKey.countryDetail(iso2: iso2, language: language),
              let snapshot = await snapshots.read(CountryDetailSnapshot.self, key: key)
        else {
            return nil
        }
        guard let detail = snapshot.payload.toDomain() else {
            snapshots.reportInvalidPayload()
            return nil
        }
        return detail
    }

    public func refreshDetail(iso2: String, language: AppLanguage) async throws(CountryError) -> CountryDetail {
        let key = DetailKey(iso2: iso2, language: language)
        return try await detailInFlight.run(key) { () async throws(CountryError) -> CountryDetail in
            try await fetchDetail(iso2: iso2, language: language)
        }
    }

    private func fetchDetail(iso2: String, language: AppLanguage) async throws(CountryError) -> CountryDetail {
        let output: Operations.GetCountry.Output
        do {
            output = try await client.getCountry(path: .init(iso2: iso2), query: .init(lang: .init(language)))
        } catch {
            reporter.reportNetworkFailure(error)
            throw .unavailable
        }

        switch output {
        case let .ok(ok):
            let detail: CountryDetail
            do throws(CountryError) {
                detail = switch ok.body {
                case let .json(body):
                    try body.toDomain()
                }
            } catch {
                // 서버 로그에는 200 으로 남아 앱만 알 수 있으므로 보고한다.
                reporter.reportMappingFailure(operationID: OperationID.getCountry)
                throw error
            }
            // 영숫자 밖의 iso2 는 서버가 거절하므로 여기 오지 않는다. 와도 저장만 건너뛴다.
            if let key = SnapshotKey.countryDetail(iso2: iso2, language: language) {
                await snapshots.write(CountryDetailSnapshot(detail), key: key)
            }
            return detail
        case let .default(statusCode, response):
            throw rejection(operationID: OperationID.getCountry, statusCode: statusCode, response: response)
        }
    }

    private func rejection(
        operationID: String,
        statusCode: Int,
        response: Components.Responses._Error
    ) -> CountryError {
        if ServerErrorCode.isServerFailure(statusCode: statusCode) {
            return .unavailable
        }
        if ServerErrorCode(response) == .countryNotFound {
            return .notFound
        }
        reporter.reportUnexpectedServerResponse(
            operationID: operationID,
            statusCode: statusCode,
            serverCode: ServerErrorCode.rawCode(of: response)
        )
        return .invalidData
    }
}

private struct DetailKey: Hashable {
    let iso2: String
    let language: AppLanguage
}

/// 나라 목록은 요청이 하나뿐이라 키가 하나다.
private struct ListKey: Hashable {}

private enum OperationID {
    static let listCountries = "listCountries"
    static let getCountry = "getCountry"
}
