//
//  AppGateViewModelTests.swift
//  AllEndsTests
//

@testable import AllEnds
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import PersistenceTesting
import Testing

@MainActor
@Suite("AppGateViewModel")
struct AppGateViewModelTests {
    private let store = InMemoryKeyValueStore()
    private let reporter = SpyDiagnosticReporter()
    private let clock = TestClock()
    private let wait = ManualWait()

    // MARK: 우선순위

    @Test("강제 업데이트가 닫을 수 없는 공지보다 먼저다")
    func required_beatsBlockingNotice() {
        let policy = Fixture.policy(minimum: "2.0", latest: "2.0")
        let viewModel = makeViewModel(appVersion: "1.0")

        viewModel.update(config: AppConfig(update: policy, notices: [Fixture.notice(id: 1, isDismissible: false)]))

        #expect(viewModel.gate == .requiredUpdate(policy))
    }

    @Test("닫을 수 없는 공지가 권장 업데이트보다 먼저다")
    func blockingNotice_beatsRecommended() {
        let blocking = Fixture.notice(id: 1, isDismissible: false)
        let viewModel = makeViewModel(appVersion: "1.0")

        viewModel.update(config: AppConfig(update: Fixture.policy(minimum: "1.0", latest: "1.1"), notices: [blocking]))

        #expect(viewModel.gate == .blockingNotice(blocking))
    }

    @Test("권장 업데이트가 닫을 수 있는 공지보다 먼저다")
    func recommended_beatsDismissibleNotice() {
        let policy = Fixture.policy(minimum: "1.0", latest: "1.1")
        let viewModel = makeViewModel(appVersion: "1.0")

        viewModel.update(config: AppConfig(update: policy, notices: [Fixture.notice(id: 1, isDismissible: true)]))

        #expect(viewModel.gate == .recommendedUpdate(policy))
    }

    @Test("업데이트가 필요 없으면 닫을 수 있는 공지를 보인다")
    func upToDate_showsDismissibleNotice() {
        let notice = Fixture.notice(id: 1, isDismissible: true)
        let viewModel = makeViewModel(appVersion: "1.1")

        viewModel.update(config: AppConfig(update: Fixture.policy(minimum: "1.0", latest: "1.1"), notices: [notice]))

        #expect(viewModel.gate == .notice(notice))
    }

    @Test("설정이 없으면 덮지 않는다")
    func noConfig_isNone() async {
        let viewModel = makeViewModel(repository: StubConfigRepository(cached: nil))

        await viewModel.start()

        #expect(viewModel.gate == .none)
    }

    @Test("앱 버전을 해석하지 못하면 업데이트를 요구하지 않는다")
    func unparsableAppVersion_noUpdate() {
        let viewModel = makeViewModel(appVersion: "1.0-beta")

        viewModel.update(config: AppConfig(update: Fixture.policy(minimum: "9.0", latest: "9.0"), notices: []))

        #expect(viewModel.gate == .none)
    }

    // MARK: 권장 업데이트 닫기

    @Test("권장 업데이트를 닫으면 같은 최신 버전으로는 다음 실행에도 다시 뜨지 않는다")
    func dismissRecommended_sameVersion_staysHidden() {
        let config = AppConfig(update: Fixture.policy(minimum: "1.0", latest: "1.1"), notices: [])
        let first = makeViewModel(appVersion: "1.0")
        first.update(config: config)
        first.dismiss()

        let next = makeViewModel(appVersion: "1.0")
        next.update(config: config)

        #expect(first.gate == .none)
        #expect(next.gate == .none)
    }

    @Test("권장 업데이트를 닫은 뒤 더 새 버전이 나오면 다시 뜬다")
    func dismissRecommended_newerVersion_showsAgain() {
        let viewModel = makeViewModel(appVersion: "1.0")
        viewModel.update(config: AppConfig(update: Fixture.policy(minimum: "1.0", latest: "1.1"), notices: []))
        viewModel.dismiss()

        let newer = Fixture.policy(minimum: "1.0", latest: "1.2")
        viewModel.update(config: AppConfig(update: newer, notices: []))

        #expect(viewModel.gate == .recommendedUpdate(newer))
    }

    @Test("닫은 버전을 읽지 못하면 보고하고 권장 업데이트를 보인다")
    func dismissedVersionUndecodable_reportsAndShowsRecommended() {
        let policy = Fixture.policy(minimum: "1.0", latest: "1.1")
        let viewModel = makeViewModel(
            store: InMemoryKeyValueStore(values: ["dismissedUpdateVersion": Data("x".utf8)]),
            appVersion: "1.0"
        )

        viewModel.update(config: AppConfig(update: policy, notices: []))

        #expect(viewModel.gate == .recommendedUpdate(policy))
        #expect(reporter.reported.count == 1)
    }

    // MARK: 공지

    @Test("닫을 수 있는 공지를 닫으면 기억하고 다음 공지를 보인다")
    func dismissNotice_showsNext() {
        let repository = StubConfigRepository()
        let second = Fixture.notice(id: 2, isDismissible: true)
        let viewModel = makeViewModel(repository: repository)
        viewModel.update(config: AppConfig(update: nil, notices: [Fixture.notice(id: 1, isDismissible: true), second]))

        viewModel.dismiss()

        #expect(repository.dismissedIDs == [1])
        #expect(viewModel.gate == .notice(second))
    }

    @Test("닫을 수 없는 공지는 닫아도 남는다")
    func dismissBlockingNotice_stays() {
        let repository = StubConfigRepository()
        let blocking = Fixture.notice(id: 1, isDismissible: false)
        let viewModel = makeViewModel(repository: repository)
        viewModel.update(config: AppConfig(update: nil, notices: [blocking]))

        viewModel.dismiss()

        #expect(repository.dismissedIDs.isEmpty)
        #expect(viewModel.gate == .blockingNotice(blocking))
    }

    @Test("공지 기간이 끝난 뒤 다시 판정하면 사라진다")
    func reevaluate_afterNoticeEnds_isNone() {
        let ending = Fixture.notice(id: 1, isDismissible: false, endsAt: Date(timeIntervalSince1970: 60))
        let viewModel = makeViewModel()
        viewModel.update(config: AppConfig(update: nil, notices: [ending]))

        clock.advance(by: 60)
        viewModel.reevaluate()

        #expect(viewModel.gate == .none)
    }

    @Test("앱을 쓰는 중에 막는 공지가 끝나면 그 시각에 풀린다")
    func boundary_blockingNoticeEnds_unblocks() async throws {
        let ending = Fixture.notice(id: 1, isDismissible: false, endsAt: Date(timeIntervalSince1970: 60))
        let viewModel = makeViewModel()
        viewModel.update(config: AppConfig(update: nil, notices: [ending]))
        let boundary = try #require(viewModel.boundaryTask)

        clock.advance(by: 60)
        wait.release()
        await boundary.value

        #expect(wait.requested == [.seconds(60)])
        #expect(viewModel.gate == .none)
    }

    @Test("앱을 쓰는 중에 공지 시작 시각이 오면 그때 보인다")
    func boundary_noticeStarts_shows() async throws {
        let upcoming = Fixture.notice(id: 1, isDismissible: true, startsAt: Date(timeIntervalSince1970: 30))
        let viewModel = makeViewModel()
        viewModel.update(config: AppConfig(update: nil, notices: [upcoming]))
        let boundary = try #require(viewModel.boundaryTask)

        clock.advance(by: 30)
        wait.release()
        await boundary.value

        #expect(viewModel.gate == .notice(upcoming))
    }

    @Test("다시 판정하면 앞서 예약한 경계 대기를 취소한다")
    func reevaluate_cancelsPreviousBoundary() throws {
        let ending = Fixture.notice(id: 1, isDismissible: false, endsAt: Date(timeIntervalSince1970: 60))
        let viewModel = makeViewModel()
        viewModel.update(config: AppConfig(update: nil, notices: [ending]))
        let first = try #require(viewModel.boundaryTask)

        viewModel.reevaluate()

        #expect(first.isCancelled)
    }

    @Test("닫은 공지가 끝나는 시각에는 깨지 않는다")
    func dismissedNotice_endTime_isNotBoundary() {
        let repository = StubConfigRepository()
        let viewModel = makeViewModel(repository: repository)
        viewModel.update(config: AppConfig(update: nil, notices: [Fixture.notice(
            id: 1,
            isDismissible: true,
            endsAt: Date(timeIntervalSince1970: 60)
        )]))

        viewModel.dismiss()

        #expect(viewModel.boundaryTask == nil)
    }

    @Test("대기가 끝난 뒤 돌아오기 전에 취소된 경계 작업은 다시 판정하지 않는다")
    func cancelledAfterWait_doesNotEvaluate() async throws {
        let wait = ManualWait(ignoresCancellation: true)
        let ending = Fixture.notice(id: 1, isDismissible: false, endsAt: Date(timeIntervalSince1970: 60))
        let viewModel = makeViewModel(wait: wait)
        viewModel.update(config: AppConfig(update: nil, notices: [ending]))
        let first = try #require(viewModel.boundaryTask)
        await wait.untilWaiting(count: 1)
        viewModel.reevaluate()

        clock.advance(by: 60)
        wait.release()
        await first.value

        #expect(viewModel.gate == .blockingNotice(ending))
        // 다시 판정하며 예약한 두 번째 대기는 취소돼도 끝나지 않으므로 풀어 주고 끝나기를 기다린다.
        let second = try #require(viewModel.boundaryTask)
        await wait.untilWaiting(count: 2)
        wait.release()
        await second.value
    }

    @Test("다음 경계가 없으면 기다리지 않는다")
    func noUpcomingBoundary_doesNotWait() {
        let viewModel = makeViewModel()

        viewModel.update(config: AppConfig(update: nil, notices: [Fixture.notice(id: 1, isDismissible: true)]))

        #expect(viewModel.boundaryTask == nil)
    }

    // MARK: 시작

    @Test("시작하면 저장된 마지막 설정으로 판정한다(오프라인에서도 강제 업데이트 유지)")
    func start_usesCachedConfig() async {
        let policy = Fixture.policy(minimum: "2.0", latest: "2.0")
        let viewModel = makeViewModel(
            repository: StubConfigRepository(cached: AppConfig(update: policy, notices: [])),
            appVersion: "1.0"
        )

        await viewModel.start()

        #expect(viewModel.gate == .requiredUpdate(policy))
    }

    @Test("새 설정을 먼저 받았으면 늦게 끝난 저장본 읽기가 덮지 않는다")
    func start_afterUpdate_keepsReceivedConfig() async {
        let cached = AppConfig(update: Fixture.policy(minimum: "2.0", latest: "2.0"), notices: [])
        let viewModel = makeViewModel(repository: StubConfigRepository(cached: cached), appVersion: "1.0")

        viewModel.update(config: AppConfig(update: nil, notices: []))
        await viewModel.start()

        #expect(viewModel.gate == .none)
    }

    private func makeViewModel(
        repository: StubConfigRepository = StubConfigRepository(),
        store: InMemoryKeyValueStore? = nil,
        appVersion: String = "1.0",
        wait: ManualWait? = nil
    ) -> AppGateViewModel {
        let clock = clock
        let wait = wait ?? self.wait
        return AppGateViewModel(
            configRepository: repository,
            store: store ?? self.store,
            reporter: reporter,
            appVersion: AppVersion(string: appVersion),
            now: { clock.now },
            wait: { try await wait.wait($0) }
        )
    }
}

private enum Fixture {
    static let storeURL = URL(string: "https://apps.apple.com/app/id0")

    static func policy(minimum: String, latest: String) -> UpdatePolicy {
        guard let minimumVersion = AppVersion(string: minimum),
              let latestVersion = AppVersion(string: latest),
              let storeURL
        else {
            preconditionFailure("고정 값이 잘못되었다.")
        }
        return UpdatePolicy(minimumVersion: minimumVersion, latestVersion: latestVersion, storeURL: storeURL)
    }

    static func notice(
        id: Int,
        isDismissible: Bool,
        startsAt: Date = Date(timeIntervalSince1970: 0),
        endsAt: Date? = nil
    ) -> Notice {
        Notice(
            id: id,
            title: "공지 \(id)",
            body: "본문",
            url: nil,
            isDismissible: isDismissible,
            startsAt: startsAt,
            endsAt: endsAt
        )
    }
}

/// 테스트가 풀어 줄 때까지 기다리는 대기. 실제 시계를 쓰지 않는다.
///
/// `release()` 한 번이 먼저 시작한 대기 하나를 끝낸다. 대기가 아직 시작되지 않았으면 다음 대기가 바로 끝난다.
/// 기본은 취소되면 기다림을 멈추고 던진다. `ignoresCancellation` 이면 취소돼도 풀어 줄 때까지 기다리고 던지지 않는다
/// (기다림이 끝난 뒤 돌아오기 전에 취소된 경우를 만든다).
@MainActor
private final class ManualWait {
    private(set) var requested: [Duration] = []
    private var pending: [AsyncStream<Void>.Continuation] = []
    private var permits = 0
    private var waiters: [(count: Int, continuation: CheckedContinuation<Void, Never>)] = []
    private let ignoresCancellation: Bool

    init(ignoresCancellation: Bool = false) {
        self.ignoresCancellation = ignoresCancellation
    }

    func wait(_ duration: Duration) async throws {
        requested.append(duration)
        resumeWaiters()
        if permits > 0 {
            permits -= 1
        } else {
            let (stream, continuation) = AsyncStream<Void>.makeStream()
            pending.append(continuation)
            if ignoresCancellation {
                // 바깥 작업이 취소돼도 이 작업은 취소되지 않아 풀어 줄 때까지 기다린다.
                await Task { for await _ in stream {} }.value
                return
            }
            for await _ in stream {}
        }
        try Task.checkCancellation()
    }

    /// 대기가 `count` 번 시작될 때까지 기다린다.
    func untilWaiting(count: Int) async {
        guard requested.count < count else { return }
        await withCheckedContinuation { waiters.append((count, $0)) }
    }

    private func resumeWaiters() {
        let ready = waiters.filter { requested.count >= $0.count }
        waiters.removeAll { requested.count >= $0.count }
        ready.forEach { $0.continuation.resume() }
    }

    func release() {
        if pending.isEmpty {
            permits += 1
        } else {
            pending.removeFirst().finish()
        }
    }
}
