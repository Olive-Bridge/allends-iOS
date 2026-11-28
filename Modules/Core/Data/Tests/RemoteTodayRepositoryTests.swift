//
//  RemoteTodayRepositoryTests.swift
//  DataTests
//

@testable import Data
import Diagnostics
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import Networking
import Persistence
import PersistenceTesting
import Testing

@Suite("RemoteTodayRepository")
struct RemoteTodayRepositoryTests {
    private let reporter = SpyDiagnosticReporter()
    private let store = InMemorySnapshotStore()

    @Test("성공하면 그 날짜 키로 저장해 cached 가 같은 값을 돌려준다")
    func refreshCountry_ok_savesSnapshot() async throws {
        let date = try RepositoryTestSupport.today()
        let repository = try makeRepository(api: StubAPI(today: { _ in Self.ok() }))

        let fetched = try await repository.refreshCountry(on: date)

        #expect(await repository.cachedCountry(on: date) == fetched)
    }

    @Test("400 DATE_OUT_OF_RANGE 는 dateOutOfRange")
    func refreshCountry_dateOutOfRange_throwsDateOutOfRange() async throws {
        let repository = try makeRepository(api: StubAPI(today: { _ in Self.rejected(400, "DATE_OUT_OF_RANGE") }))

        await #expect(throws: TodayError.dateOutOfRange) {
            try await repository.refreshCountry(on: RepositoryTestSupport.today())
        }
    }

    @Test("404 ROTATION_NOT_STARTED 는 rotationNotStarted")
    func refreshCountry_rotationNotStarted_throwsRotationNotStarted() async throws {
        let repository = try makeRepository(api: StubAPI(today: { _ in Self.rejected(404, "ROTATION_NOT_STARTED") }))

        await #expect(throws: TodayError.rotationNotStarted) {
            try await repository.refreshCountry(on: RepositoryTestSupport.today())
        }
    }

    @Test("5xx 는 보고하지 않고 unavailable")
    func refreshCountry_serverFailure_throwsUnavailableWithoutReport() async throws {
        let repository = try makeRepository(api: StubAPI(today: { _ in Self.rejected(503, "ROTATION_NOT_READY") }))

        await #expect(throws: TodayError.unavailable) {
            try await repository.refreshCountry(on: RepositoryTestSupport.today())
        }
        #expect(reporter.reported.isEmpty)
    }

    @Test("예상 밖 4xx 는 보고하고 invalidData")
    func refreshCountry_unexpectedRejection_reportsAndThrowsInvalidData() async throws {
        let repository = try makeRepository(api: StubAPI(today: { _ in Self.rejected(400, "VALIDATION_FAILED") }))

        await #expect(throws: TodayError.invalidData) {
            try await repository.refreshCountry(on: RepositoryTestSupport.today())
        }
        #expect(reporter.reported.map(\.summary) == ["ServerError(400 VALIDATION_FAILED)"])
    }

    @Test("전송 실패는 보고하고 unavailable")
    func refreshCountry_transportFailure_reportsAndThrowsUnavailable() async throws {
        let error = RepositoryTestSupport.clientError(URLError(.cannotConnectToHost), operationID: "getToday")
        let repository = try makeRepository(api: StubAPI(today: { _ in throw error }))

        await #expect(throws: TodayError.unavailable) {
            try await repository.refreshCountry(on: RepositoryTestSupport.today())
        }
        #expect(reporter.reported.map(\.operationID) == ["getToday"])
    }

    @Test("취소는 보고하지 않는다")
    func refreshCountry_cancelled_doesNotReport() async throws {
        let error = RepositoryTestSupport.clientError(CancellationError(), operationID: "getToday")
        let repository = try makeRepository(api: StubAPI(today: { _ in throw error }))

        _ = try? await repository.refreshCountry(on: RepositoryTestSupport.today())

        #expect(reporter.reported.isEmpty)
    }

    @Test("저장에 실패해도 서버 결과를 돌려주고 저장 실패를 보고한다")
    func refreshCountry_storeFails_returnsResultAndReports() async throws {
        let repository = try RemoteTodayRepository(
            client: StubAPI(today: { _ in Self.ok() }),
            store: FailingSnapshotStore(),
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )

        let country = try await repository.refreshCountry(on: RepositoryTestSupport.today())

        #expect(country.iso2 == "KR")
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.operationFailed"])
    }

    @Test("저장본을 해석하지 못하면 nil 이고 보고한다")
    func cachedCountry_corrupted_returnsNilAndReports() async throws {
        let date = try RepositoryTestSupport.today()
        await store.set(Data("not json".utf8), for: SnapshotKey.today(date))
        let repository = try makeRepository(api: StubAPI())

        let cached = await repository.cachedCountry(on: date)

        #expect(cached == nil)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("200 응답을 해석하지 못하면 매핑 실패를 보고하고 invalidData")
    func refreshCountry_badDate_reportsMappingFailure() async throws {
        let output = Operations.GetToday.Output.ok(.init(body: .json(ResponseFixtures.today(date: "2026/11/28"))))
        let repository = try makeRepository(api: StubAPI(today: { _ in output }))

        await #expect(throws: TodayError.invalidData) {
            try await repository.refreshCountry(on: RepositoryTestSupport.today())
        }
        #expect(reporter.reported.map(\.errorType) == ["MappingError"])
    }

    private func makeRepository(api: StubAPI) throws -> RemoteTodayRepository {
        try RemoteTodayRepository(
            client: api,
            store: store,
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )
    }

    private static func ok() -> Operations.GetToday.Output {
        .ok(.init(body: .json(ResponseFixtures.today())))
    }

    private static func rejected(_ status: Int, _ code: String) -> Operations.GetToday.Output {
        .default(statusCode: status, RepositoryTestSupport.errorBody(code: code))
    }
}
