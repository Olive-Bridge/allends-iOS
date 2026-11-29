//
//  ReminderViewModelTests.swift
//  MyPrayerTests
//

import Domain
import DomainTesting
@testable import MyPrayer
import Testing

@MainActor
@Suite("ReminderViewModel")
struct ReminderViewModelTests {
    private func time(_ hour: Int, _ minute: Int) throws -> ReminderTime {
        try #require(ReminderTime(hour: hour, minute: minute))
    }

    private let disabled = ReminderSettings(isEnabled: false, times: ReminderSettings.defaultTimes)

    @Test("켤 때 권한을 묻지 않았으면 묻고 저장한다")
    func setEnabled_notDetermined_requestsAndSaves() async {
        let controller = StubReminderController(settings: disabled, authorization: .notDetermined)
        let viewModel = ReminderViewModel(controller: controller)

        await viewModel.setEnabled(true)

        #expect(controller.requestCount == 1)
        #expect(controller.storedSettings.isEnabled)
    }

    @Test("이미 허용돼 있으면 켤 때 묻지 않는다")
    func setEnabled_authorized_doesNotRequest() async {
        let controller = StubReminderController(settings: disabled, authorization: .authorized)
        let viewModel = ReminderViewModel(controller: controller)

        await viewModel.setEnabled(true)

        #expect(controller.requestCount == 0)
    }

    @Test("켤 때 거부하면 권한 안내를 보여 준다")
    func setEnabled_declined_showsPermissionNotice() async {
        let controller = StubReminderController(
            settings: disabled,
            authorization: .notDetermined,
            grantsOnRequest: false
        )
        let viewModel = ReminderViewModel(controller: controller)

        await viewModel.setEnabled(true)

        #expect(viewModel.showsPermissionNotice)
    }

    @Test("거부된 상태로 읽으면 켜져 있는 동안 권한 안내를 보여 준다")
    func load_denied_showsPermissionNotice() async {
        let viewModel = ReminderViewModel(controller: StubReminderController(authorization: .denied))

        await viewModel.load()

        #expect(viewModel.showsPermissionNotice)
    }

    @Test("끄면 권한이 거부돼 있어도 안내를 보여 주지 않는다")
    func setEnabled_off_hidesPermissionNotice() async {
        let viewModel = ReminderViewModel(controller: StubReminderController(authorization: .denied))
        await viewModel.load()

        await viewModel.setEnabled(false)

        #expect(!viewModel.showsPermissionNotice)
    }

    @Test("시각을 더하면 저장하고 다시 예약하게 한다")
    func addTime_savesSettings() async throws {
        let controller = try StubReminderController(settings: ReminderSettings(isEnabled: true, times: [time(7, 0)]))
        let viewModel = ReminderViewModel(controller: controller)

        let expected = try [time(7, 0), time(6, 0)]

        await viewModel.addTime()

        #expect(controller.updates.last?.times == expected)
    }

    @Test("3개가 꽉 차 있으면 더하지 않고 저장하지 않는다")
    func addTime_full_noUpdate() async {
        let controller = StubReminderController()
        let viewModel = ReminderViewModel(controller: controller)

        await viewModel.addTime()

        #expect(viewModel.settings.times.count == ReminderSettings.maximumTimeCount)
        #expect(controller.updates.isEmpty)
    }

    @Test("시각을 지우면 저장한다")
    func removeTime_savesSettings() async throws {
        let controller = StubReminderController()
        let viewModel = ReminderViewModel(controller: controller)

        let expected = try [time(12, 30), time(21, 0)]

        await viewModel.removeTime(at: 0)

        #expect(controller.updates.last?.times == expected)
    }

    @Test("다른 행과 같은 시각으로는 바꾸지 않는다")
    func setTime_duplicate_ignored() async throws {
        let controller = StubReminderController()
        let viewModel = ReminderViewModel(controller: controller)

        try await viewModel.setTime(time(7, 0), at: 1)

        #expect(viewModel.settings == .default)
        #expect(controller.updates.isEmpty)
    }

    @Test("같은 시각으로 바꾸려 하면 기다린 뒤 그 행만 되돌린다")
    func setTime_duplicate_revertsThatRowAfterDelay() async throws {
        let viewModel = ReminderViewModel(controller: StubReminderController(), revertDelay: {})

        try await viewModel.setTime(time(7, 0), at: 1)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(at: 1) == 1)
        #expect(viewModel.revision(at: 0) == 0)
    }

    /// 시계 없이 테스트가 풀어 줄 때까지(또는 취소될 때까지) 기다리는 되돌리기 지연.
    /// 취소가 빠지면 대기가 끝나지 않아 시간 제한으로 실패한다.
    ///
    /// 관문 하나에 대기 하나만 쓴다. 기다리던 작업이 취소되면 스트림이 끝나, 같은 관문으로 시작한 다음 되돌리기는
    /// 기다리지 않고 바로 끝난다. 한 테스트에서 되돌리기를 다시 시작하려면 `makeGate()` 를 새로 부른다.
    private func makeGate() -> (delay: @MainActor () async throws -> Void, release: () -> Void) {
        let (stream, continuation) = AsyncStream<Void>.makeStream()
        let delay: @MainActor () async throws -> Void = {
            // 풀어 주면 첫 값을 받고 끝난다. 취소되면 스트림이 끝나 아래에서 던진다.
            for await _ in stream {
                return
            }
            try Task.checkCancellation()
        }
        return (delay, { continuation.yield(()) })
    }

    @Test("기다리는 동안 같은 행에 새 값이 오면 되돌리지 않고 새 값을 저장한다", .timeLimit(.minutes(1)))
    func setTime_duplicateThenNewValue_cancelsRevert() async throws {
        let controller = StubReminderController()
        let viewModel = ReminderViewModel(controller: controller, revertDelay: makeGate().delay)
        let picked = try time(21, 30)

        try await viewModel.setTime(time(21, 0), at: 0)
        await viewModel.setTime(picked, at: 0)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(at: 0) == 0)
        #expect(controller.updates.last?.times.first == picked)
    }

    @Test("중복을 지나 원래 시각으로 돌아오면 되돌리지 않고 저장하지 않는다", .timeLimit(.minutes(1)))
    func setTime_duplicateThenOriginal_cancelsRevert() async throws {
        let controller = StubReminderController()
        let viewModel = ReminderViewModel(controller: controller, revertDelay: makeGate().delay)

        try await viewModel.setTime(time(12, 30), at: 0)
        try await viewModel.setTime(time(7, 0), at: 0)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(at: 0) == 0)
        #expect(controller.updates.isEmpty)
    }

    @Test("다른 행을 바꿔도 기다리던 행의 되돌리기는 남는다", .timeLimit(.minutes(1)))
    func setTime_otherRow_keepsPendingRevert() async throws {
        let gate = makeGate()
        let viewModel = ReminderViewModel(controller: StubReminderController(), revertDelay: gate.delay)

        try await viewModel.setTime(time(7, 0), at: 1)
        try await viewModel.setTime(time(8, 0), at: 0)
        gate.release()
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(at: 1) == 1)
    }

    @Test("되돌린 행이 있을 때 앞 행을 지우면 밀려 온 행이 그 횟수를 물려받지 않는다")
    func removeTime_afterRevert_resetsRevisions() async throws {
        let viewModel = ReminderViewModel(controller: StubReminderController(), revertDelay: {})
        try await viewModel.setTime(time(7, 0), at: 1)
        await viewModel.lastRevert?.value
        try #require(viewModel.revision(at: 1) == 1)

        await viewModel.removeTime(at: 0)

        #expect(viewModel.revision(at: 1) == 0)
    }

    @Test("행을 지우면 기다리던 되돌리기를 취소한다", .timeLimit(.minutes(1)))
    func removeTime_cancelsPendingRevert() async throws {
        let viewModel = ReminderViewModel(controller: StubReminderController(), revertDelay: makeGate().delay)
        try await viewModel.setTime(time(7, 0), at: 2)

        await viewModel.removeTime(at: 0)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(at: 2) == 0)
        #expect(viewModel.revision(at: 1) == 0)
    }

    @Test("시각을 바꾸면 그 자리에 저장한다")
    func setTime_new_savesAtIndex() async throws {
        let controller = StubReminderController()
        let viewModel = ReminderViewModel(controller: controller)

        let picked = try time(8, 15)

        await viewModel.setTime(picked, at: 0)

        #expect(controller.updates.last?.times.first == picked)
    }
}
