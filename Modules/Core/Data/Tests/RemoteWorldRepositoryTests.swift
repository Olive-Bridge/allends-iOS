//
//  RemoteWorldRepositoryTests.swift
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

@Suite("RemoteWorldRepository")
struct RemoteWorldRepositoryTests {
    private let reporter = SpyDiagnosticReporter()
    private let store = InMemorySnapshotStore()

    @Test("성공하면 저장해 cached 가 같은 값을 돌려준다")
    func refreshStats_ok_savesSnapshot() async throws {
        let api = StubAPI(world: { _ in .ok(.init(body: .json(ResponseFixtures.world()))) })
        let repository = try makeRepository(api: api)

        let fetched = try await repository.refreshStats()

        #expect(await repository.cachedStats() == fetched)
    }

    @Test("503 UPSTREAM_UNAVAILABLE 는 보고하지 않고 unavailable")
    func refreshStats_upstreamUnavailable_throwsUnavailable() async throws {
        let response = RepositoryTestSupport.errorBody(code: "UPSTREAM_UNAVAILABLE")
        let repository = try makeRepository(api: StubAPI(world: { _ in .default(statusCode: 503, response) }))

        await #expect(throws: WorldError.unavailable) {
            try await repository.refreshStats()
        }
        #expect(reporter.reported.isEmpty)
    }

    @Test("비율을 해석하지 못하면 invalidData 이고 저장하지 않는다")
    func refreshStats_badPercent_throwsInvalidDataWithoutSaving() async throws {
        let repository = try makeRepository(api: StubAPI(world: { _ in
            .ok(.init(body: .json(ResponseFixtures.world(christianPct: "1e2"))))
        }))

        await #expect(throws: WorldError.invalidData) {
            try await repository.refreshStats()
        }
        #expect(await store.values.isEmpty)
    }

    @Test("저장본이 없으면 nil 이고 보고하지 않는다")
    func cachedStats_missing_returnsNilWithoutReport() async throws {
        let repository = try makeRepository(api: StubAPI())

        let cached = await repository.cachedStats()

        #expect(cached == nil)
        #expect(reporter.reported.isEmpty)
    }

    @Test("200 응답의 비율을 해석하지 못하면 매핑 실패를 보고한다")
    func refreshStats_badPercent_reportsMappingFailure() async throws {
        let repository = try makeRepository(api: StubAPI(world: { _ in
            .ok(.init(body: .json(ResponseFixtures.world(christianPct: "1E+1"))))
        }))

        _ = try? await repository.refreshStats()

        #expect(reporter.reported.map(\.errorType) == ["MappingError"])
    }

    @Test("저장본의 비율은 문자열이라 이진 소수로 바뀌지 않고 그대로 돌아온다")
    func cachedStats_roundTripsDecimalExactly() async throws {
        let api = StubAPI(world: { _ in .ok(.init(body: .json(ResponseFixtures.world(christianPct: "31.2254")))) })
        let repository = try makeRepository(api: api)
        _ = try await repository.refreshStats()

        let cached = await repository.cachedStats()

        #expect(cached?.christianPercent == Decimal(string: "31.2254", locale: Locale(identifier: "en_US_POSIX")))
    }

    @Test("저장본의 비율 문자열을 해석하지 못하면 nil 이고 보고한다")
    func cachedStats_badStoredPercent_returnsNilAndReports() async throws {
        let api = StubAPI(world: { _ in .ok(.init(body: .json(ResponseFixtures.world(christianPct: "31.2254")))) })
        let repository = try makeRepository(api: api)
        _ = try await repository.refreshStats()
        let saved = try #require(await store.values["world"])
        let text = try #require(String(bytes: saved, encoding: .utf8))
        await store.set(Data(text.replacingOccurrences(of: "\"31.2254\"", with: "\"abc\"").utf8), for: "world")

        let cached = await repository.cachedStats()

        #expect(cached == nil)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    private func makeRepository(api: StubAPI) throws -> RemoteWorldRepository {
        try RemoteWorldRepository(
            client: api,
            store: store,
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )
    }
}
