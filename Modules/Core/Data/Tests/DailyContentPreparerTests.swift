//
//  DailyContentPreparerTests.swift
//  DataTests
//

@testable import Data
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import Networking
import os
import Persistence
import PersistenceTesting
import Testing

@Suite("DailyContentPreparer")
struct DailyContentPreparerTests {
    private let reporter = SpyDiagnosticReporter()
    private let store = InMemorySnapshotStore()

    @Test("내일이 서버 범위 밖이면 오늘 코드와 그 나라 상세만 저장한다")
    func prepare_tomorrowOutOfRange_savesTodayOnly() async throws {
        let api = StubAPI(today: Self.todayHandler(tomorrow: .rejected), country: { _ in Self.detailOK() })
        let preparer = try makePreparer(api: api)

        await preparer.prepare(language: .english)

        #expect(await Set(store.values.keys) == ["today_2026-11-28", "country_KR_en"])
    }

    @Test("현지 내일이 UTC 기준 범위 밖이면 내일은 묻지 않는다")
    func prepare_tomorrowBeyondUTCRange_skipsRequest() async throws {
        let api = StubAPI(today: Self.todayHandler(tomorrow: .country("JP")), country: { _ in Self.detailOK() })
        // 한국 오전 9시 전: 현지는 11-28, UTC 는 아직 11-27 이라 서버는 11-28 까지만 받는다.
        let preparer = try makePreparer(api: api, utcToday: #require(LocalDate(year: 2026, month: 11, day: 27)))

        await preparer.prepare(language: .korean)

        #expect(api.recordedCalls.filter { !$0.isGetCountry } == [.getToday(date: "2026-11-28")])
    }

    @Test("내일이 범위 안이면 두 나라의 상세를 모두 받는다")
    func prepare_tomorrowAvailable_fetchesBothDetails() async throws {
        let api = StubAPI(today: Self.todayHandler(tomorrow: .country("JP")), country: { _ in Self.detailOK() })
        let preparer = try makePreparer(api: api)

        await preparer.prepare(language: .korean)

        #expect(api.recordedCalls.filter(\.isGetCountry) == [
            .getCountry(iso2: "KR", lang: "ko"),
            .getCountry(iso2: "JP", lang: "ko"),
        ])
    }

    @Test("오늘을 받지 못해도 정리는 한다")
    func prepare_todayFails_stillCleans() async throws {
        await store.set(Data(), for: "today_2026-11-20")
        let failure = RepositoryTestSupport.clientError(URLError(.timedOut), operationID: "getToday")
        let preparer = try makePreparer(api: StubAPI(today: { _ in throw failure }))

        await preparer.prepare(language: .english)

        #expect(await store.values.isEmpty)
    }

    @Test("어제보다 오래된 상세·세계 현황은 지우고 어제 것은 둔다")
    func prepare_cleansSnapshotsOlderThanYesterday() async throws {
        try await store.set(Self.envelope(savedOn: "2026-11-26"), for: "country_JP_en")
        try await store.set(Self.envelope(savedOn: "2026-11-27"), for: "country_FR_en")
        try await store.set(Self.envelope(savedOn: "2026-11-25"), for: "world")
        let preparer = try makePreparer(api: StubAPI(today: { _ in Self.rejected() }))

        await preparer.prepare(language: .english)

        #expect(await Set(store.values.keys) == ["country_FR_en"])
    }

    @Test("어제·오늘의 today 키와 나라 목록·설정은 지우지 않는다")
    func prepare_keepsRecentTodayAndNonStatsSnapshots() async throws {
        let kept = ["today_2026-11-27", "today_2026-11-29", "country-list", "config"]
        for key in kept {
            try await store.set(Self.envelope(savedOn: "2026-01-01"), for: key)
        }
        await store.set(Data(), for: "today_2026-11-26")
        let preparer = try makePreparer(api: StubAPI(today: { _ in Self.rejected() }))

        await preparer.prepare(language: .english)

        #expect(await Set(store.values.keys) == Set(kept))
    }

    @Test("해석할 수 없는 상세 저장본은 지운다")
    func prepare_unreadableDetail_isRemoved() async throws {
        await store.set(Data("not json".utf8), for: "country_KR_ko")
        let preparer = try makePreparer(api: StubAPI(today: { _ in Self.rejected() }))

        await preparer.prepare(language: .english)

        #expect(await store.values.isEmpty)
    }

    @Test("겹쳐 부르면 진행 중인 준비에 합류해 서버를 한 번만 부른다")
    func prepare_overlapping_joinsRunningPreparation() async throws {
        let (gate, openGate) = AsyncStream<Void>.makeStream()
        let (joined, signalJoined) = AsyncStream<Void>.makeStream()
        let api = StubAPI(
            today: { input in
                if input.query.date == "2026-11-28" {
                    // 두 번째 호출이 합류할 때까지 첫 준비를 붙잡아 둔다.
                    for await _ in gate {
                        break
                    }
                }
                return Self.rejected()
            }
        )
        let preparer = try makePreparer(api: api, onJoin: { signalJoined.yield() })

        let first = Task { await preparer.prepare(language: .english) }
        let second = Task { await preparer.prepare(language: .english) }
        for await _ in joined {
            break
        }
        openGate.yield()
        openGate.finish()
        await first.value
        await second.value

        #expect(api.recordedCalls == [.getToday(date: "2026-11-28"), .getToday(date: "2026-11-29")])
    }

    @Test("오늘과 내일이 같은 나라면 상세를 한 번만 받는다")
    func prepare_sameCountryTwice_fetchesDetailOnce() async throws {
        let api = StubAPI(today: Self.todayHandler(tomorrow: .country("KR")), country: { _ in Self.detailOK() })
        let preparer = try makePreparer(api: api)

        await preparer.prepare(language: .english)

        #expect(api.recordedCalls.filter(\.isGetCountry) == [.getCountry(iso2: "KR", lang: "en")])
    }

    @Test("날짜를 해석할 수 없는 today 키는 지운다")
    func prepare_unparsableTodayKey_isRemoved() async throws {
        await store.set(Data(), for: "today_garbage")
        let preparer = try makePreparer(api: StubAPI(today: { _ in Self.rejected() }))

        await preparer.prepare(language: .english)

        #expect(await store.values["today_garbage"] == nil)
    }

    @Test("저장본 읽기가 실패하면 지우지 않고 둔다")
    func prepare_readFailure_keepsSnapshot() async throws {
        let failing = ReadFailingSnapshotStore(keys: ["country_KR_en", "world"])
        let preparer = try makePreparer(api: StubAPI(today: { _ in Self.rejected() }), store: failing)

        await preparer.prepare(language: .english)

        #expect(await failing.removedKeys.isEmpty)
    }

    @Test("정리가 저장본을 본 직후 새 저장본이 들어오면 새 저장본은 남는다")
    func prepare_writeDuringClean_keepsFreshSnapshot() async throws {
        let fresh = try Self.envelope(savedOn: "2026-11-28")
        let racing = try RacingSnapshotStore(
            key: "country_JP_en",
            stale: Self.envelope(savedOn: "2026-11-20"),
            fresh: fresh
        )
        let preparer = try makePreparer(api: StubAPI(today: { _ in Self.rejected() }), store: racing)

        await preparer.prepare(language: .english)

        #expect(await racing.values["country_JP_en"] == fresh)
    }

    @Test("정리는 서버를 부르기 전에 한다")
    func prepare_cleansBeforeNetwork() async throws {
        try await store.set(Self.envelope(savedOn: "2026-11-20"), for: "country_JP_en")
        let store = store
        let observed = OSAllocatedUnfairLock<Bool?>(initialState: nil)
        let api = StubAPI(today: { _ in
            let stale = await store.values["country_JP_en"] != nil
            observed.withLock { $0 = $0 ?? stale }
            return Self.rejected()
        })
        let preparer = try makePreparer(api: api)

        await preparer.prepare(language: .english)

        #expect(observed.withLock { $0 } == false)
    }

    private func makePreparer(
        api: StubAPI,
        store cleanedStore: (any SnapshotStore)? = nil,
        utcToday: LocalDate? = nil,
        onJoin: (@Sendable () -> Void)? = nil
    ) throws -> DailyContentPreparer {
        let dateProvider = try StubCurrentDateProvider(today: RepositoryTestSupport.today(), utcToday: utcToday)
        return DailyContentPreparer(
            todayRepository: RemoteTodayRepository(
                client: api,
                store: store,
                dateProvider: dateProvider,
                reporter: reporter
            ),
            countryRepository: RemoteCountryRepository(
                client: api,
                store: store,
                dateProvider: dateProvider,
                reporter: reporter
            ),
            store: cleanedStore ?? store,
            dateProvider: dateProvider,
            reporter: reporter,
            onJoin: onJoin
        )
    }

    private enum Tomorrow {
        case rejected
        case country(String)
    }

    /// 오늘(2026-11-28)은 KR, 내일은 `tomorrow` 대로 답한다.
    private static func todayHandler(
        tomorrow: Tomorrow
    ) -> StubAPI.Handler<Operations.GetToday.Input, Operations.GetToday.Output> {
        { input in
            if input.query.date == "2026-11-28" {
                return .ok(.init(body: .json(ResponseFixtures.today(date: input.query.date, iso2: "KR"))))
            }
            switch tomorrow {
            case .rejected:
                return .default(statusCode: 400, RepositoryTestSupport.errorBody(code: "DATE_OUT_OF_RANGE"))
            case let .country(iso2):
                return .ok(.init(body: .json(ResponseFixtures.today(date: input.query.date, iso2: iso2))))
            }
        }
    }

    private static func rejected() -> Operations.GetToday.Output {
        .default(statusCode: 400, RepositoryTestSupport.errorBody(code: "DATE_OUT_OF_RANGE"))
    }

    private static func detailOK() -> Operations.GetCountry.Output {
        .ok(.init(body: .json(ResponseFixtures.detail())))
    }

    /// payload 가 비어 있는 봉투. 정리는 savedOn 만 읽는다.
    private static func envelope(savedOn: String) throws -> Data {
        let date = try RepositoryTestSupport.date(savedOn)
        return try JSONEncoder().encode(Snapshot(savedOn: date, payload: [String]()))
    }
}

private extension StubAPI.Call {
    var isGetCountry: Bool {
        if case .getCountry = self {
            return true
        }
        return false
    }
}

/// 키 목록은 주지만 읽기는 실패하는 `SnapshotStore`. 지운 키를 기록한다.
private actor ReadFailingSnapshotStore: SnapshotStore {
    private let storedKeys: [String]
    private(set) var removedKeys: [String] = []

    init(keys: [String]) {
        storedKeys = keys
    }

    func data(for _: String) throws(PersistenceError) -> Data? {
        throw .operationFailed
    }

    func set(_: Data, for _: String) {}

    func remove(_ key: String) {
        removedKeys.append(key)
    }

    func remove(_: String, if _: @Sendable (Data) -> Bool) throws(PersistenceError) -> Bool {
        throw .operationFailed
    }

    func keys(withPrefix prefix: String) -> [String] {
        storedKeys.filter { $0.hasPrefix(prefix) }
    }
}

/// 정리가 `key` 를 처음 보고 난 직후, 다른 작업이 새 저장본을 쓴 것처럼 동작하는 `SnapshotStore`.
///
/// 정리가 읽기와 지우기를 따로 하면 사이에 들어온 새 저장본을 지운다. 한 번에 하면 새 저장본이 남는다.
private actor RacingSnapshotStore: SnapshotStore {
    private(set) var values: [String: Data]
    private let key: String
    private var pendingWrite: Data?

    init(key: String, stale: Data, fresh: Data) {
        self.key = key
        values = [key: stale]
        pendingWrite = fresh
    }

    func data(for key: String) -> Data? {
        defer { landPendingWrite(for: key) }
        return values[key]
    }

    func set(_ data: Data, for key: String) {
        values[key] = data
    }

    func remove(_ key: String) {
        values.removeValue(forKey: key)
    }

    func remove(_ key: String, if shouldRemove: @Sendable (Data) -> Bool) -> Bool {
        defer { landPendingWrite(for: key) }
        guard let data = values[key], shouldRemove(data) else {
            return false
        }
        values.removeValue(forKey: key)
        return true
    }

    func keys(withPrefix prefix: String) -> [String] {
        values.keys.filter { $0.hasPrefix(prefix) }
    }

    private func landPendingWrite(for key: String) {
        guard key == self.key, let pendingWrite else { return }
        values[key] = pendingWrite
        self.pendingWrite = nil
    }
}
