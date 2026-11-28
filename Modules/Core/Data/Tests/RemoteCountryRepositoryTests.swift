//
//  RemoteCountryRepositoryTests.swift
//  DataTests
//

@testable import Data
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import Networking
import PersistenceTesting
import Testing

@Suite("RemoteCountryRepository")
struct RemoteCountryRepositoryTests {
    private let reporter = SpyDiagnosticReporter()
    private let store = InMemorySnapshotStore()

    @Test("상세를 받으면 언어별 키로 저장해 cached 가 같은 값을 돌려준다")
    func refreshDetail_ok_savesSnapshot() async throws {
        let repository = try makeRepository(api: StubAPI(country: { _ in Self.detailOK() }))

        let fetched = try await repository.refreshDetail(iso2: "KR", language: .simplifiedChinese)

        #expect(await repository.cachedDetail(iso2: "KR", language: .simplifiedChinese) == fetched)
    }

    @Test("상세 저장본은 언어마다 따로다")
    func cachedDetail_otherLanguage_returnsNil() async throws {
        let repository = try makeRepository(api: StubAPI(country: { _ in Self.detailOK() }))
        _ = try await repository.refreshDetail(iso2: "KR", language: .korean)

        #expect(await repository.cachedDetail(iso2: "KR", language: .english) == nil)
    }

    @Test("상세 키는 country_<ISO2>_<lang> 이고 lang 의 - 는 _ 다")
    func refreshDetail_ok_usesLanguageKey() async throws {
        let repository = try makeRepository(api: StubAPI(country: { _ in Self.detailOK() }))

        _ = try await repository.refreshDetail(iso2: "KR", language: .traditionalChinese)

        #expect(await Array(store.values.keys) == ["country_KR_zh_Hant"])
    }

    @Test("요청에 iso2 와 언어를 그대로 보낸다")
    func refreshDetail_sendsIso2AndLanguage() async throws {
        let api = StubAPI(country: { _ in Self.detailOK() })
        let repository = try makeRepository(api: api)

        _ = try await repository.refreshDetail(iso2: "kr", language: .portuguese)

        #expect(api.recordedCalls == [.getCountry(iso2: "kr", lang: "pt")])
    }

    @Test("404 COUNTRY_NOT_FOUND 는 보고하지 않고 notFound")
    func refreshDetail_notFound_throwsNotFound() async throws {
        let response = RepositoryTestSupport.errorBody(code: "COUNTRY_NOT_FOUND")
        let repository = try makeRepository(api: StubAPI(country: { _ in .default(statusCode: 404, response) }))

        await #expect(throws: CountryError.notFound) {
            try await repository.refreshDetail(iso2: "XX", language: .korean)
        }
        #expect(reporter.reported.isEmpty)
    }

    @Test("422 거절은 보고하고 invalidData")
    func refreshDetail_validationFailed_reportsAndThrowsInvalidData() async throws {
        let response = RepositoryTestSupport.errorBody(code: "VALIDATION_FAILED")
        let repository = try makeRepository(api: StubAPI(country: { _ in .default(statusCode: 422, response) }))

        await #expect(throws: CountryError.invalidData) {
            try await repository.refreshDetail(iso2: "K!", language: .korean)
        }
        #expect(reporter.reported.map(\.operationID) == ["getCountry"])
    }

    @Test("5xx 는 unavailable")
    func refreshCountries_serverFailure_throwsUnavailable() async throws {
        let response = RepositoryTestSupport.errorBody(code: "INTERNAL_ERROR")
        let repository = try makeRepository(api: StubAPI(countries: { _ in .default(statusCode: 500, response) }))

        await #expect(throws: CountryError.unavailable) {
            try await repository.refreshCountries()
        }
    }

    @Test("목록을 받으면 저장해 cached 가 같은 값을 돌려준다")
    func refreshCountries_ok_savesSnapshot() async throws {
        let repository = try makeRepository(api: StubAPI(countries: { _ in
            .ok(.init(body: .json(ResponseFixtures.countryList())))
        }))

        let fetched = try await repository.refreshCountries()

        #expect(await repository.cachedCountries() == fetched)
    }

    @Test("전송 실패는 보고하고 unavailable")
    func refreshCountries_transportFailure_reportsAndThrowsUnavailable() async throws {
        let error = RepositoryTestSupport.clientError(URLError(.timedOut), operationID: "listCountries")
        let repository = try makeRepository(api: StubAPI(countries: { _ in throw error }))

        await #expect(throws: CountryError.unavailable) {
            try await repository.refreshCountries()
        }
        #expect(reporter.reported.map(\.operationID) == ["listCountries"])
    }

    @Test("저장본의 종교를 앱이 모르면 nil 이고 보고한다")
    func cachedDetail_unknownStoredValue_returnsNilAndReports() async throws {
        let json = try Self.detailSnapshotJSON(replacing: "\"christianity\"", with: "\"zoroastrianism\"")
        await store.set(json, for: "country_KR_ko")
        let repository = try makeRepository(api: StubAPI())

        let cached = await repository.cachedDetail(iso2: "KR", language: .korean)

        #expect(cached == nil)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("저장본의 종교 비율 문자열을 해석하지 못하면 nil 이고 보고한다")
    func cachedDetail_badStoredReligionPercent_returnsNilAndReports() async throws {
        let json = try Self.detailSnapshotJSON(replacing: "\"30.25\"", with: "\"abc\"")
        await store.set(json, for: "country_KR_ko")
        let repository = try makeRepository(api: StubAPI())

        let cached = await repository.cachedDetail(iso2: "KR", language: .korean)

        #expect(cached == nil)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("200 상세를 해석하지 못하면 매핑 실패를 보고하고 invalidData")
    func refreshDetail_badPercent_reportsMappingFailure() async throws {
        let body = ResponseFixtures.detail(stats: ResponseFixtures.stats(religionPct: "1e1"))
        let repository = try makeRepository(api: StubAPI(country: { _ in .ok(.init(body: .json(body))) }))

        await #expect(throws: CountryError.invalidData) {
            try await repository.refreshDetail(iso2: "KR", language: .korean)
        }
        #expect(reporter.reported.map(\.errorType) == ["MappingError"])
    }

    @Test("파일 이름이 될 수 없는 iso2 는 저장본을 읽지 않고 nil")
    func cachedDetail_invalidIso2_returnsNilWithoutStoreAccess() async throws {
        // FailingSnapshotStore 는 접근하면 실패를 보고하므로, 보고가 없으면 저장소에 가지 않은 것이다.
        let repository = try RemoteCountryRepository(
            client: StubAPI(),
            store: FailingSnapshotStore(),
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )

        let cached = await repository.cachedDetail(iso2: "../KR", language: .korean)

        #expect(cached == nil)
        #expect(reporter.reported.isEmpty)
    }

    @Test("파일 이름이 될 수 없는 iso2 는 결과를 돌려주고 저장하지 않는다")
    func refreshDetail_invalidIso2_returnsWithoutSaving() async throws {
        let repository = try makeRepository(api: StubAPI(country: { _ in Self.detailOK() }))

        _ = try await repository.refreshDetail(iso2: "K R", language: .korean)

        #expect(await store.values.isEmpty)
    }

    private func makeRepository(api: StubAPI) throws -> RemoteCountryRepository {
        try RemoteCountryRepository(
            client: api,
            store: store,
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )
    }

    private static func detailOK() -> Operations.GetCountry.Output {
        .ok(.init(body: .json(ResponseFixtures.detail())))
    }

    /// 정상 상세를 저장한 JSON 에서 한 값을 바꾼다.
    private static func detailSnapshotJSON(replacing target: String, with replacement: String) throws -> Data {
        let detail = try ResponseFixtures.detail().toDomain()
        let snapshot = try Snapshot(savedOn: RepositoryTestSupport.today(), payload: CountryDetailSnapshot(detail))
        let text = try #require(String(bytes: JSONEncoder().encode(snapshot), encoding: .utf8))
        // 픽스처 기본값이 바뀌면 치환이 조용히 빠진다. 원인이 픽스처라는 것을 실패 메시지로 바로 알린다.
        try #require(text.contains(target), "픽스처 저장본에 \(target) 가 없다(ResponseFixtures 기본값이 바뀌었는지 본다)")
        return Data(text.replacingOccurrences(of: target, with: replacement).utf8)
    }
}
