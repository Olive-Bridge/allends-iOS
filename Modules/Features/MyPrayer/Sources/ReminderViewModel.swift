//
//  ReminderViewModel.swift
//  MyPrayer
//

import Domain
import Observation

/// 기도 알림 섹션의 상태. 켜기·시각을 바꾸면 `ReminderControlling` 에 저장하고 예약을 다시 맞추게 한다.
///
/// 권한은 iOS 설정에서 바뀔 수 있으므로 나의 기도 화면이 나타날 때·앱이 다시 활성화될 때(`load()`) 다시 읽는다.
@MainActor
@Observable
final class ReminderViewModel {
    private(set) var settings: ReminderSettings
    /// 아직 읽지 않았으면 `nil`.
    private(set) var authorization: ReminderAuthorization?
    /// 행마다 시각 바꾸기를 거절해 되돌린 횟수. 화면이 그 행을 다시 만들어 고른 값을 저장된 값으로 되돌린다
    /// (값이 그대로면 관찰이 알리지 않아 `DatePicker` 에 고른 시각이 남는다).
    private var revisions: [Int: Int] = [:]

    @ObservationIgnored private let controller: any ReminderControlling
    @ObservationIgnored private let revertDelay: @MainActor () async throws -> Void
    /// 행마다 기다리는 되돌리기. 그 행에 새 값이 오면 취소한다.
    @ObservationIgnored private var pendingReverts: [Int: Task<Void, Never>] = [:]
    /// 마지막으로 시작한 되돌리기. **테스트 전용**: 되돌리기가 끝나기(또는 취소되기)를 기다릴 때만 읽는다.
    @ObservationIgnored private(set) var lastRevert: Task<Void, Never>?

    /// - Parameter revertDelay: 거절한 시각을 되돌리기 전에 기다린다. 취소되면 던진다.
    ///   compact `DatePicker` 는 휠이 멈출 때마다 값을 쓰므로, 다른 행의 시각을 지나가기만 해도 바로 되돌리면
    ///   팝오버가 닫힌다. 그래서 잠시 기다리고, 그 사이 같은 행에 새 값이 오면 되돌리지 않는다. 테스트가 바꿔 넣는다.
    init(
        controller: any ReminderControlling,
        revertDelay: @escaping @MainActor () async throws -> Void = { try await Task.sleep(for: Revert.delay) }
    ) {
        self.controller = controller
        self.revertDelay = revertDelay
        settings = controller.settings()
    }

    /// `index` 번째 시각 행의 되돌린 횟수. 행의 식별자에 섞는다.
    func revision(at index: Int) -> Int {
        revisions[index, default: 0]
    }

    /// 켜져 있는데 권한이 거부돼 있어 시각 대신 iOS 설정 안내를 보여야 하는지.
    var showsPermissionNotice: Bool {
        settings.isEnabled && authorization == .denied
    }

    func load() async {
        settings = controller.settings()
        authorization = await controller.authorization()
    }

    /// 켜면서 권한을 아직 묻지 않았으면 묻는다.
    func setEnabled(_ isEnabled: Bool) async {
        guard isEnabled != settings.isEnabled else { return }
        settings.isEnabled = isEnabled
        if isEnabled, await controller.authorization() == .notDetermined {
            authorization = await controller.requestAuthorization()
        }
        await controller.updateSettings(settings)
    }

    /// `index` 번째 시각을 바꾼다. 다른 행과 같은 시각이면 바꾸지 않고, 잠시 뒤 그 행을 저장된 시각으로 되돌린다.
    func setTime(_ time: ReminderTime, at index: Int) async {
        pendingReverts.removeValue(forKey: index)?.cancel()
        guard settings.times.indices.contains(index), settings.times[index] != time else { return }
        guard !settings.times.contains(time) else {
            scheduleRevert(at: index)
            return
        }
        var times = settings.times
        times[index] = time
        settings.setTimes(times)
        await controller.updateSettings(settings)
    }

    /// 아직 없는 다음 후보 시각을 더한다. 꽉 찼으면 아무것도 하지 않는다.
    func addTime() async {
        let before = settings
        settings.addNextTime()
        guard settings != before else { return }
        await controller.updateSettings(settings)
    }

    private func scheduleRevert(at index: Int) {
        let task = Task { [weak self, revertDelay] in
            do {
                try await revertDelay()
            } catch {
                // 같은 행에 새 값이 와서 취소됐다. 되돌리지 않는다.
                return
            }
            // 지연이 끝난 뒤 메인 액터로 돌아오기 전에 취소될 수 있다(기본 `Task.sleep` 도 이때는 던지지 않는다).
            // 취소돼도 던지지 않는 지연도 함께 막는다(지우지 않는다).
            guard !Task.isCancelled, let self else { return }
            pendingReverts[index] = nil
            revisions[index, default: 0] += 1
        }
        pendingReverts[index] = task
        lastRevert = task
    }

    func removeTime(at index: Int) async {
        guard settings.times.indices.contains(index) else { return }
        // 행 자리가 밀리므로 자리로 둔 되돌리기 상태를 비운다(지운 행의 값이 다른 행에 남지 않게).
        pendingReverts.values.forEach { $0.cancel() }
        pendingReverts = [:]
        revisions = [:]
        var times = settings.times
        times.remove(at: index)
        settings.setTimes(times)
        await controller.updateSettings(settings)
    }
}

private enum Revert {
    /// 휠을 돌리는 동안의 값 쓰기 간격보다 길고, 놓은 뒤 되돌아가는 것이 늦게 느껴지지 않을 만큼.
    static let delayMilliseconds = 800
    static let delay = Duration.milliseconds(delayMilliseconds)
}
