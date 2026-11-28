//
//  RemoteConfigRepositoryTests.swift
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

@Suite("RemoteConfigRepository")
struct RemoteConfigRepositoryTests {
    private let reporter = SpyDiagnosticReporter()
    private let store = InMemorySnapshotStore()
    private let settings = InMemoryKeyValueStore()
    private static let now = Date(timeIntervalSince1970: 1_795_870_000)

    @Test("정상 응답의 업데이트 정책을 버전 값으로 바꾼다")
    func refreshConfig_ok_mapsUpdatePolicy() async throws {
        let repository = try makeRepository(response: Self.response(update: Self.policy()))

        let config = try await repository.refreshConfig(language: .korean)

        #expect(config.update?.minimumVersion == AppVersion(string: "1.1"))
    }

    @Test("update 가 null 이면 정책이 없다")
    func refreshConfig_nullUpdate_hasNoPolicy() async throws {
        let repository = try makeRepository(response: Self.response(update: nil))

        let config = try await repository.refreshConfig(language: .korean)

        #expect(config.update == nil)
    }

    @Test("정책 버전을 해석하지 못하면 매핑 실패를 보고하고 invalidData")
    func refreshConfig_badVersion_reportsAndThrowsInvalidData() async throws {
        let update = Components.Schemas.UpdatePolicyOut(
            minVersion: "1.x",
            latestVersion: "1.2",
            storeUrl: "https://apps.apple.com/app/id0"
        )
        let repository = try makeRepository(response: Self.response(update: update))

        await #expect(throws: ConfigError.invalidData) {
            try await repository.refreshConfig(language: .korean)
        }
        #expect(reporter.reported.map(\.errorType) == ["MappingError"])
    }

    @Test("받은 설정을 저장해 오프라인에서도 cached 로 읽는다")
    func refreshConfig_ok_savesSnapshot() async throws {
        let repository = try makeRepository(response: Self.response(update: Self.policy()))

        let fetched = try await repository.refreshConfig(language: .korean)

        #expect(await repository.cachedConfig() == fetched)
    }

    @Test("요청에 platform=ios 와 앱 언어를 보낸다")
    func refreshConfig_sendsPlatformAndLanguage() async throws {
        let recorder = QueryRecorder()
        let api = StubAPI(config: { input in
            await recorder.record(input.query)
            return .ok(.init(body: .json(.init(update: nil, notices: []))))
        })
        let repository = try makeRepository(api: api)

        _ = try await repository.refreshConfig(language: .traditionalChinese)

        #expect(await recorder.queries == [.init(platform: .ios, lang: .zhHant)])
    }

    @Test("닫은 공지는 보이지 않는다")
    func visibleNotices_dismissed_isHidden() throws {
        let repository = try makeRepository(response: Self.response(update: nil))
        let config = AppConfig(update: nil, notices: [Self.notice(id: 1, dismissible: true)])

        repository.dismissNotice(id: 1)

        #expect(repository.visibleNotices(in: config, now: Self.now).isEmpty)
    }

    @Test("닫을 수 없는 공지는 닫았다고 기억해도 보인다")
    func visibleNotices_notDismissible_staysVisible() throws {
        let repository = try makeRepository(response: Self.response(update: nil))
        let config = AppConfig(update: nil, notices: [Self.notice(id: 2, dismissible: false)])

        repository.dismissNotice(id: 2)

        #expect(repository.visibleNotices(in: config, now: Self.now).map(\.id) == [2])
    }

    @Test("기간 밖 공지는 보이지 않는다(시작 전, 끝난 뒤)")
    func visibleNotices_outsidePeriod_isHidden() throws {
        let repository = try makeRepository(response: Self.response(update: nil))
        let notStarted = Self.notice(id: 3, startsAt: Self.now.addingTimeInterval(60), endsAt: nil)
        let ended = Self.notice(id: 4, startsAt: Self.now.addingTimeInterval(-120), endsAt: Self.now)
        let current = Self.notice(
            id: 5,
            startsAt: Self.now.addingTimeInterval(-60),
            endsAt: Self.now.addingTimeInterval(60)
        )
        let config = AppConfig(update: nil, notices: [notStarted, ended, current])

        #expect(repository.visibleNotices(in: config, now: Self.now).map(\.id) == [5])
    }

    @Test("5xx 는 보고하지 않고 unavailable")
    func refreshConfig_serverFailure_throwsUnavailable() async throws {
        let response = RepositoryTestSupport.errorBody(code: "INTERNAL_ERROR")
        let repository = try makeRepository(api: StubAPI(config: { _ in .default(statusCode: 500, response) }))

        await #expect(throws: ConfigError.unavailable) {
            try await repository.refreshConfig(language: .korean)
        }
        #expect(reporter.reported.isEmpty)
    }

    @Test("예상 밖 4xx 는 보고하고 invalidData")
    func refreshConfig_unexpectedRejection_reportsAndThrowsInvalidData() async throws {
        let response = RepositoryTestSupport.errorBody(code: "VALIDATION_FAILED")
        let repository = try makeRepository(api: StubAPI(config: { _ in .default(statusCode: 422, response) }))

        await #expect(throws: ConfigError.invalidData) {
            try await repository.refreshConfig(language: .korean)
        }
        #expect(reporter.reported.map(\.summary) == ["ServerError(422 VALIDATION_FAILED)"])
    }

    @Test("저장본의 정책 버전을 해석하지 못하면 nil 이고 보고한다")
    func cachedConfig_badStoredVersion_returnsNilAndReports() async throws {
        let repository = try makeRepository(response: Self.response(update: Self.policy()))
        _ = try await repository.refreshConfig(language: .korean)
        let saved = try #require(await store.values["config"])
        let text = try #require(String(bytes: saved, encoding: .utf8))
        await store.set(Data(text.replacingOccurrences(of: "\"1.1\"", with: "\"x\"").utf8), for: "config")

        let cached = await repository.cachedConfig()

        #expect(cached == nil)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("닫은 공지 id 를 해석하지 못하면 공지를 보이고 보고한다")
    func visibleNotices_corruptedDismissedIDs_showsNoticeAndReports() throws {
        let corrupted = InMemoryKeyValueStore(values: ["dismissedNoticeIDs": Data("x".utf8)])
        let repository = try RemoteConfigRepository(
            client: StubAPI(),
            settings: corrupted,
            store: store,
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )
        let config = AppConfig(update: nil, notices: [Self.notice(id: 1, dismissible: true)])

        let visible = repository.visibleNotices(in: config, now: Self.now)

        #expect(visible.map(\.id) == [1])
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("주소를 해석하지 못한 공지만 빼고 업데이트 정책은 지킨다")
    func refreshConfig_badNoticeURL_keepsPolicyAndOtherNotices() async throws {
        let repository = try makeRepository(response: Self.responseWithBadNotice())

        let config = try await repository.refreshConfig(language: .korean)

        #expect(config.update != nil)
        #expect(config.notices.map(\.id) == [1])
    }

    @Test("주소를 해석하지 못한 공지를 빼면 매핑 실패를 보고한다")
    func refreshConfig_badNoticeURL_reportsMappingFailure() async throws {
        let repository = try makeRepository(response: Self.responseWithBadNotice())

        _ = try await repository.refreshConfig(language: .korean)

        #expect(reporter.reported.map(\.errorType) == ["MappingError"])
    }

    private func makeRepository(response: Components.Schemas.ConfigResponse) throws -> RemoteConfigRepository {
        try makeRepository(api: StubAPI(config: { _ in .ok(.init(body: .json(response))) }))
    }

    private func makeRepository(api: StubAPI) throws -> RemoteConfigRepository {
        try RemoteConfigRepository(
            client: api,
            settings: settings,
            store: store,
            dateProvider: StubCurrentDateProvider(today: RepositoryTestSupport.today()),
            reporter: reporter
        )
    }

    private static func policy() -> Components.Schemas.UpdatePolicyOut {
        .init(minVersion: "1.1", latestVersion: "1.2.0", storeUrl: "https://apps.apple.com/app/id0")
    }

    private static func response(update: Components.Schemas.UpdatePolicyOut?) -> Components.Schemas.ConfigResponse {
        .init(update: update, notices: [
            .init(id: 1, title: "공지", body: "본문", url: nil, dismissible: true, startsAt: now, endsAt: nil),
        ])
    }

    private static func responseWithBadNotice() -> Components.Schemas.ConfigResponse {
        .init(update: policy(), notices: [
            .init(id: 1, title: "공지", body: "본문", url: nil, dismissible: true, startsAt: now, endsAt: nil),
            .init(id: 2, title: "공지", body: "본문", url: "not a url", dismissible: true, startsAt: now, endsAt: nil),
        ])
    }

    private static func notice(
        id: Int,
        dismissible: Bool = true,
        startsAt: Date = now.addingTimeInterval(-60),
        endsAt: Date? = nil
    ) -> Notice {
        Notice(
            id: id,
            title: "공지",
            body: "본문",
            url: nil,
            isDismissible: dismissible,
            startsAt: startsAt,
            endsAt: endsAt
        )
    }
}

/// 서버에 보낸 쿼리를 기록한다.
private actor QueryRecorder {
    private(set) var queries: [Operations.GetConfig.Input.Query] = []

    func record(_ query: Operations.GetConfig.Input.Query) {
        queries.append(query)
    }
}
