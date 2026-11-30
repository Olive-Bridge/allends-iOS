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

    private let disabled = ReminderSettings(isEnabled: false, times: ReminderSettings.sampleTimes)

    /// 꽉 찬 표본 설정(7:00, 12:30, 21:00)에 지금 시각을 정해 둔 뷰 모델.
    private func makeViewModel(
        _ controller: StubReminderController = StubReminderController(),
        revertDelay: @escaping @MainActor () async throws -> Void = {},
        now: ReminderTime? = nil
    ) throws -> ReminderViewModel {
        let now = try now ?? time(14, 37)
        return ReminderViewModel(controller: controller, revertDelay: revertDelay, currentTime: { now })
    }

    /// 이른 순서로 `index` 번째 행의 식별자.
    private func rowID(_ viewModel: ReminderViewModel, _ index: Int) throws -> Int {
        try #require(viewModel.rows.indices.contains(index) ? viewModel.rows[index].id : nil)
    }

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

    @Test("시각을 더하면 지금 시각을 이른 순서 자리에 저장한다")
    func addTime_now_savesSorted() async throws {
        let controller = try StubReminderController(settings: ReminderSettings(isEnabled: true, times: [time(21, 0)]))
        let viewModel = try makeViewModel(controller, now: time(14, 37))

        await viewModel.addTime()

        #expect(try controller.updates.last?.times == [time(14, 37), time(21, 0)])
    }

    @Test("지금 시각이 이미 있으면 1시간 뒤를 더한다")
    func addTime_nowTaken_addsHourLater() async throws {
        let controller = try StubReminderController(settings: ReminderSettings(isEnabled: true, times: [time(14, 0)]))
        let viewModel = try makeViewModel(controller, now: time(14, 0))

        await viewModel.addTime()

        #expect(try viewModel.rows.map(\.time) == [time(14, 0), time(15, 0)])
    }

    @Test("3개가 꽉 차 있으면 더하지 않고 저장하지 않는다")
    func addTime_full_noUpdate() async throws {
        let controller = StubReminderController()
        let viewModel = try makeViewModel(controller)

        await viewModel.addTime()

        #expect(viewModel.rows.count == ReminderSettings.maximumTimeCount)
        #expect(controller.updates.isEmpty)
    }

    @Test("시각을 지우면 저장한다")
    func removeTime_savesSettings() async throws {
        let controller = StubReminderController()
        let viewModel = try makeViewModel(controller)

        try await viewModel.removeTime(ofRow: rowID(viewModel, 0))

        #expect(try controller.updates.last?.times == [time(12, 30), time(21, 0)])
    }

    @Test("시각을 바꾸면 이른 순서로 다시 놓고 행은 식별자를 지킨다")
    func setTime_later_movesRowKeepingID() async throws {
        let controller = StubReminderController()
        let viewModel = try makeViewModel(controller)
        let moved = try rowID(viewModel, 0)

        try await viewModel.setTime(time(22, 0), forRow: moved)

        #expect(try viewModel.rows.map(\.time) == [time(12, 30), time(21, 0), time(22, 0)])
        #expect(viewModel.rows.last?.id == moved)
        #expect(try controller.updates.last?.times == [time(12, 30), time(21, 0), time(22, 0)])
    }

    @Test("다른 행과 같은 시각으로는 바꾸지 않는다")
    func setTime_duplicate_ignored() async throws {
        let controller = StubReminderController()
        let viewModel = try makeViewModel(controller)

        try await viewModel.setTime(time(7, 0), forRow: rowID(viewModel, 1))

        #expect(viewModel.settings == .sampleFull)
        #expect(controller.updates.isEmpty)
    }

    @Test("같은 시각으로 바꾸려 하면 기다린 뒤 그 행만 되돌린다")
    func setTime_duplicate_revertsThatRowAfterDelay() async throws {
        let viewModel = try makeViewModel()
        let rejected = try rowID(viewModel, 1)
        let other = try rowID(viewModel, 0)

        try await viewModel.setTime(time(7, 0), forRow: rejected)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(of: rejected) == 1)
        #expect(viewModel.revision(of: other) == 0)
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
        let viewModel = try makeViewModel(controller, revertDelay: makeGate().delay)
        let row = try rowID(viewModel, 0)
        let picked = try time(21, 30)

        try await viewModel.setTime(time(21, 0), forRow: row)
        await viewModel.setTime(picked, forRow: row)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(of: row) == 0)
        #expect(controller.updates.last?.times.contains(picked) == true)
    }

    @Test("중복을 지나 원래 시각으로 돌아오면 되돌리지 않고 저장하지 않는다", .timeLimit(.minutes(1)))
    func setTime_duplicateThenOriginal_cancelsRevert() async throws {
        let controller = StubReminderController()
        let viewModel = try makeViewModel(controller, revertDelay: makeGate().delay)
        let row = try rowID(viewModel, 0)

        try await viewModel.setTime(time(12, 30), forRow: row)
        try await viewModel.setTime(time(7, 0), forRow: row)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(of: row) == 0)
        #expect(controller.updates.isEmpty)
    }

    @Test("다른 행을 바꿔 순서가 달라져도 기다리던 행의 되돌리기는 그 행에 남는다", .timeLimit(.minutes(1)))
    func setTime_otherRow_keepsPendingRevert() async throws {
        let gate = makeGate()
        let viewModel = try makeViewModel(revertDelay: gate.delay)
        let waiting = try rowID(viewModel, 1)

        try await viewModel.setTime(time(7, 0), forRow: waiting)
        try await viewModel.setTime(time(23, 0), forRow: rowID(viewModel, 0))
        gate.release()
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(of: waiting) == 1)
    }

    @Test("행을 지우면 그 행의 기다리던 되돌리기를 취소한다", .timeLimit(.minutes(1)))
    func removeTime_cancelsPendingRevert() async throws {
        let viewModel = try makeViewModel(revertDelay: makeGate().delay)
        let removed = try rowID(viewModel, 2)
        try await viewModel.setTime(time(7, 0), forRow: removed)

        await viewModel.removeTime(ofRow: removed)
        await viewModel.lastRevert?.value

        #expect(viewModel.revision(of: removed) == 0)
        #expect(viewModel.rows.count == 2)
    }

    @Test("다시 읽었을 때 시각이 바뀌었으면 남은 시각의 행은 식별자를 지키고 새 시각만 새 행이다")
    func load_changedTimes_keepsMatchingRowIDs() async throws {
        let controller = StubReminderController()
        let viewModel = try makeViewModel(controller)
        let kept = try rowID(viewModel, 2)
        let before = Set(viewModel.rows.map(\.id))
        let nine = try time(9, 0)
        let changed = try [time(7, 0), nine, time(21, 0)]
        // 다른 곳(다른 화면·다음 실행 전 저장)에서 12:30 이 9:00 으로 바뀌었다.
        await controller.updateSettings(ReminderSettings(isEnabled: true, times: changed))

        await viewModel.load()

        #expect(viewModel.rows.map(\.time) == changed)
        #expect(viewModel.rows.last?.id == kept)
        let added = try #require(viewModel.rows.first { $0.time == nine })
        #expect(!before.contains(added.id))
    }

    @Test("다시 읽어도 시각이 같으면 행 식별자를 지킨다")
    func load_sameTimes_keepsRowIDs() async throws {
        let viewModel = try makeViewModel()
        let before = viewModel.rows.map(\.id)

        await viewModel.load()

        #expect(viewModel.rows.map(\.id) == before)
    }
}
