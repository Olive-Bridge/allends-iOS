//
//  ReminderCoordinatorTests.swift
//  AllEndsTests
//

@testable import AllEnds
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import os
import Testing

@MainActor
@Suite("ReminderCoordinator")
struct ReminderCoordinatorTests {
    private let scheduler = FakeReminderScheduler()
    private let settings = FakeReminderSettingsRepository()
    private let records = InMemoryPrayerRecordRepository()
    private let reporter = SpyDiagnosticReporter()
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .gmt
        return calendar
    }()

    private func today() throws -> LocalDate {
        try #require(LocalDate(string: "2026-11-29"))
    }

    /// 오늘 새벽 6시. 기본 시각 3개가 모두 아직 오지 않았다.
    private func makeCoordinator() throws -> ReminderCoordinator {
        let today = try today()
        let calendar = calendar
        let now = try #require(calendar.date(from: DateComponents(
            year: today.year,
            month: today.month,
            day: today.day,
            hour: 6
        )))
        return ReminderCoordinator(
            settingsRepository: settings,
            scheduler: scheduler,
            prayerRecords: records,
            dateProvider: StubCurrentDateProvider(today: today),
            reporter: reporter,
            now: { now },
            calendar: { calendar }
        )
    }

    @Test("다시 예약하면 기존 기도 알림을 지우고 계획대로 등록한다")
    func reschedule_replacesReminders() async throws {
        scheduler.setPending(["reminder.2026-11-01.0700"])

        try await makeCoordinator().reschedule()

        #expect(scheduler.removed == ["reminder.2026-11-01.0700"])
        #expect(scheduler.added.count == 42)
    }

    @Test("다시 예약해도 기도 알림이 아닌 예약은 지우지 않는다")
    func reschedule_keepsOtherRequests() async throws {
        scheduler.setPending(["other.1", "reminder.2026-11-01.0700"])

        try await makeCoordinator().reschedule()

        #expect(!scheduler.removed.contains("other.1"))
    }

    @Test("오늘 기도했으면 오늘 남은 알림은 등록하지 않는다")
    func reschedule_prayedToday_skipsToday() async throws {
        try records.record(iso2: "KR", on: today())

        try await makeCoordinator().reschedule()

        let today = try today()
        #expect(scheduler.added.allSatisfy { $0.date != today })
    }

    @Test("권한이 없으면 지우기만 하고 등록하지 않는다")
    func reschedule_denied_removesOnly() async throws {
        scheduler.setAuthorization(.denied)
        scheduler.setPending(["reminder.2026-11-01.0700"])

        try await makeCoordinator().reschedule()

        #expect(scheduler.removed == ["reminder.2026-11-01.0700"])
        #expect(scheduler.added.isEmpty)
    }

    @Test("등록이 거절되면 보고하고 멈춘다")
    func reschedule_addRejected_reports() async throws {
        scheduler.setAddError(.rejected(code: 3))

        try await makeCoordinator().reschedule()

        #expect(reporter.reported.map(\.errorType) == ["ReminderSchedulingError.rejected"])
        #expect(reporter.reported.first?.errorCode == 3)
        #expect(scheduler.addCallCount == 1)
    }

    @Test("시작할 때 켜져 있고 권한을 묻지 않았으면 묻는다")
    func start_notDetermined_requests() async throws {
        scheduler.setAuthorization(.notDetermined)

        try await makeCoordinator().start()

        #expect(scheduler.requestCount == 1)
        #expect(scheduler.added.count == 42)
    }

    @Test("권한이 이미 정해져 있으면 시작할 때 묻지 않는다", arguments: [
        ReminderAuthorization.authorized,
        .denied,
    ])
    func start_alreadyDetermined_doesNotRequest(authorization: ReminderAuthorization) async throws {
        scheduler.setAuthorization(authorization)

        try await makeCoordinator().start()

        #expect(scheduler.requestCount == 0)
    }

    /// 연결이 빠지면 다시 예약이 시작되지 않아 대기가 끝나지 않는다. 시간 제한으로 실패하게 한다.
    @Test("기도를 남기면 다시 예약해 오늘 남은 알림을 지운다", .timeLimit(.minutes(1)))
    func reschedulingOnRecord_record_reschedules() async throws {
        let coordinator = try makeCoordinator()
        let repository = AppContainer.reschedulingOnRecord(base: records, reminders: { coordinator })

        try repository.record(iso2: "KR", on: today())
        // 지우기가 불렸으면 다시 예약이 시작된 것이다. 그 다시 예약이 끝날 때까지 기다린다.
        await scheduler.waitForRemoveCallCount(1)
        await coordinator.lastReschedule?.value

        let today = try today()
        #expect(scheduler.added.count == 39)
        #expect(scheduler.added.allSatisfy { $0.date != today })
    }

    @Test("꺼져 있으면 시작할 때 권한을 묻지 않는다")
    func start_disabled_doesNotRequest() async throws {
        scheduler.setAuthorization(.notDetermined)
        settings.setSettings(ReminderSettings(isEnabled: false, times: ReminderSettings.sampleTimes))

        try await makeCoordinator().start()

        #expect(scheduler.requestCount == 0)
    }

    @Test("두 번 시작해도 권한은 한 번만 묻는다")
    func start_twice_requestsOnce() async throws {
        scheduler.setAuthorization(.notDetermined)
        scheduler.setGrantsOnRequest(false)
        let coordinator = try makeCoordinator()

        await coordinator.start()
        await coordinator.start()

        #expect(scheduler.requestCount == 1)
    }

    @Test("겹쳐 불러도 차례로 실행해 마지막 상태의 계획만 남는다")
    func reschedule_concurrent_serialized() async throws {
        let coordinator = try makeCoordinator()

        async let first: Void = coordinator.reschedule()
        async let second: Void = coordinator.reschedule()
        _ = await (first, second)

        #expect(scheduler.pendingCount == 42)
    }

    @Test("설정을 끄면 저장하고 기도 알림을 모두 지운다")
    func updateSettings_disabled_clearsReminders() async throws {
        let coordinator = try makeCoordinator()
        await coordinator.reschedule()

        await coordinator.updateSettings(ReminderSettings(isEnabled: false, times: ReminderSettings.sampleTimes))

        #expect(!settings.settings().isEnabled)
        #expect(scheduler.pendingCount == 0)
    }

    @Test("권한을 받으면 그 자리에서 예약한다")
    func requestAuthorization_granted_schedules() async throws {
        scheduler.setAuthorization(.notDetermined)

        let result = try await makeCoordinator().requestAuthorization()

        #expect(result == .authorized)
        #expect(scheduler.pendingCount == 42)
    }

    @Test("꺼 둔 코디네이터는 아무것도 하지 않는다")
    func disabled_doesNothing() async throws {
        let coordinator = try ReminderCoordinator(
            settingsRepository: settings,
            scheduler: scheduler,
            prayerRecords: records,
            dateProvider: StubCurrentDateProvider(today: today()),
            reporter: reporter,
            calendar: { calendar },
            isEnabled: false
        )

        await coordinator.start()
        await coordinator.reschedule()

        #expect(scheduler.requestCount == 0 && scheduler.added.isEmpty)
    }
}

/// 대기 목록을 메모리에 두는 스케줄러. 등록하면 대기 목록에 들어가고, 지우면 빠진다.
private final class FakeReminderScheduler: ReminderScheduling {
    private struct State {
        var authorization = ReminderAuthorization.authorized
        var grantsOnRequest = true
        var pending: [String] = []
        var removed: [String] = []
        var added: [ReminderRequest] = []
        var addError: ReminderSchedulingError?
        var addCallCount = 0
        var requestCount = 0
        var removeCallCount = 0
        var removeWaiters: [(count: Int, continuation: CheckedContinuation<Void, Never>)] = []
    }

    private let state = OSAllocatedUnfairLock(initialState: State())

    var removed: [String] {
        state.withLock { $0.removed }
    }

    var added: [ReminderRequest] {
        state.withLock { $0.added }
    }

    var addCallCount: Int {
        state.withLock { $0.addCallCount }
    }

    var requestCount: Int {
        state.withLock { $0.requestCount }
    }

    var pendingCount: Int {
        state.withLock { $0.pending.count }
    }

    /// `removePending(identifiers:)` 가 `count` 번 불릴 때까지 기다린다.
    func waitForRemoveCallCount(_ count: Int) async {
        await withCheckedContinuation { continuation in
            let ready = state.withLock { state in
                guard state.removeCallCount < count else { return true }
                state.removeWaiters.append((count, continuation))
                return false
            }
            if ready {
                continuation.resume()
            }
        }
    }

    func setAuthorization(_ authorization: ReminderAuthorization) {
        state.withLock { $0.authorization = authorization }
    }

    func setGrantsOnRequest(_ grants: Bool) {
        state.withLock { $0.grantsOnRequest = grants }
    }

    func setPending(_ identifiers: [String]) {
        state.withLock { $0.pending = identifiers }
    }

    func setAddError(_ error: ReminderSchedulingError?) {
        state.withLock { $0.addError = error }
    }

    func authorization() async -> ReminderAuthorization {
        state.withLock { $0.authorization }
    }

    func requestAuthorization() async -> Bool {
        state.withLock { state in
            state.requestCount += 1
            state.authorization = state.grantsOnRequest ? .authorized : .denied
            return state.grantsOnRequest
        }
    }

    func pendingIdentifiers() async -> [String] {
        state.withLock { $0.pending }
    }

    func removePending(identifiers: [String]) {
        state.withLock { state in
            state.removed.append(contentsOf: identifiers)
            state.pending.removeAll { identifiers.contains($0) }
            state.removeCallCount += 1
            let count = state.removeCallCount
            state.removeWaiters.filter { $0.count <= count }.forEach { $0.continuation.resume() }
            state.removeWaiters.removeAll { $0.count <= count }
        }
    }

    func add(_ request: ReminderRequest) async throws(ReminderSchedulingError) {
        let error: ReminderSchedulingError? = state.withLock { state in
            state.addCallCount += 1
            if let error = state.addError {
                return error
            }
            state.added.append(request)
            state.pending.removeAll { $0 == request.identifier }
            state.pending.append(request.identifier)
            return nil
        }
        if let error {
            throw error
        }
    }
}

private final class FakeReminderSettingsRepository: ReminderSettingsRepository {
    private let storage = OSAllocatedUnfairLock(initialState: ReminderSettings.sampleFull)

    func settings() -> ReminderSettings {
        storage.withLock { $0 }
    }

    func setSettings(_ settings: ReminderSettings) {
        storage.withLock { $0 = settings }
    }
}
