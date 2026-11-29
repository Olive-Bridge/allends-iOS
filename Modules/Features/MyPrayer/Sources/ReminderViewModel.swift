//
//  ReminderViewModel.swift
//  MyPrayer
//

import Domain
import Foundation
import Observation

/// 기도 알림 섹션의 상태. 켜기·시각을 바꾸면 `ReminderControlling` 에 저장하고 예약을 다시 맞추게 한다.
///
/// 시각 행은 이른 순서로 보이고, 행마다 고정 식별자가 있다. 시각을 바꿔 순서가 달라지면 행이 그 식별자로 자리를 옮기므로,
/// 바꾸는 중인 행의 시각 고르기가 다른 행의 값으로 바뀌지 않는다.
///
/// 권한은 iOS 설정에서 바뀔 수 있으므로 나의 기도 화면이 나타날 때·앱이 다시 활성화될 때(`load()`) 다시 읽는다.
@MainActor
@Observable
final class ReminderViewModel {
    /// 시각 행 하나. `id` 는 화면에 있는 동안 바뀌지 않는다.
    struct Row: Identifiable, Hashable {
        let id: Int
        var time: ReminderTime
    }

    private(set) var settings: ReminderSettings
    /// 이른 순서의 시각 행. `settings.times` 와 같은 시각이다.
    private(set) var rows: [Row] = []
    /// 아직 읽지 않았으면 `nil`.
    private(set) var authorization: ReminderAuthorization?
    /// 행마다 시각 바꾸기를 거절해 되돌린 횟수. 화면이 그 행을 다시 만들어 고른 값을 저장된 값으로 되돌린다
    /// (값이 그대로면 관찰이 알리지 않아 `DatePicker` 에 고른 시각이 남는다).
    private var revisions: [Int: Int] = [:]

    @ObservationIgnored private let controller: any ReminderControlling
    @ObservationIgnored private let revertDelay: @MainActor () async throws -> Void
    @ObservationIgnored private let currentTime: () -> ReminderTime
    @ObservationIgnored private var nextRowID = 0
    /// 행마다 기다리는 되돌리기. 그 행에 새 값이 오면 취소한다.
    @ObservationIgnored private var pendingReverts: [Int: Task<Void, Never>] = [:]
    /// 마지막으로 시작한 되돌리기. **테스트 전용**: 되돌리기가 끝나기(또는 취소되기)를 기다릴 때만 읽는다.
    @ObservationIgnored private(set) var lastRevert: Task<Void, Never>?

    /// - Parameters:
    ///   - revertDelay: 거절한 시각을 되돌리기 전에 기다린다. 취소되면 던진다.
    ///     compact `DatePicker` 는 휠이 멈출 때마다 값을 쓰므로, 다른 행의 시각을 지나가기만 해도 바로 되돌리면
    ///     팝오버가 닫힌다. 그래서 잠시 기다리고, 그 사이 같은 행에 새 값이 오면 되돌리지 않는다. 테스트가 바꿔 넣는다.
    ///   - currentTime: 지금 시각(시·분). 시각을 더할 때 이 시각부터 고른다. 테스트가 바꿔 넣는다.
    init(
        controller: any ReminderControlling,
        revertDelay: @escaping @MainActor () async throws -> Void = { try await Task.sleep(for: Revert.delay) },
        currentTime: @escaping () -> ReminderTime = ReminderViewModel.systemCurrentTime
    ) {
        self.controller = controller
        self.revertDelay = revertDelay
        self.currentTime = currentTime
        settings = controller.settings()
        rows = makeRows(for: settings.times)
    }

    /// 행의 되돌린 횟수. 행의 식별자에 섞는다.
    func revision(of rowID: Int) -> Int {
        revisions[rowID, default: 0]
    }

    /// 알림 섹션의 높이를 정하는 상태. 화면은 이 값이 바뀔 때 애니메이션을 건다.
    struct SectionLayout: Hashable {
        let isEnabled: Bool
        let showsPermissionNotice: Bool
        let rows: [Row]
    }

    var sectionLayout: SectionLayout {
        SectionLayout(isEnabled: settings.isEnabled, showsPermissionNotice: showsPermissionNotice, rows: rows)
    }

    /// 켜져 있는데 권한이 거부돼 있어 시각 대신 iOS 설정 안내를 보여야 하는지.
    var showsPermissionNotice: Bool {
        settings.isEnabled && authorization == .denied
    }

    func load() async {
        apply(controller.settings())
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

    /// 행의 시각을 바꾼다. 다른 행과 같은 시각이면 바꾸지 않고, 잠시 뒤 그 행을 저장된 시각으로 되돌린다.
    func setTime(_ time: ReminderTime, forRow rowID: Int) async {
        pendingReverts.removeValue(forKey: rowID)?.cancel()
        guard let index = rows.firstIndex(where: { $0.id == rowID }), rows[index].time != time else { return }
        guard !settings.times.contains(time) else {
            scheduleRevert(of: rowID)
            return
        }
        var changed = rows
        changed[index].time = time
        await save(changed)
    }

    /// 지금 시각을 더한다. 이미 있으면 1시간씩 뒤로 미룬다. 꽉 찼으면 아무것도 하지 않는다.
    func addTime() async {
        var added = settings
        added.addTime(preferring: currentTime())
        guard let time = added.times.first(where: { !settings.times.contains($0) }) else { return }
        nextRowID += 1
        await save(rows + [Row(id: nextRowID, time: time)])
    }

    func removeTime(ofRow rowID: Int) async {
        guard rows.contains(where: { $0.id == rowID }) else { return }
        pendingReverts.removeValue(forKey: rowID)?.cancel()
        revisions[rowID] = nil
        await save(rows.filter { $0.id != rowID })
    }

    // MARK: - 행

    /// 행을 이른 순서로 놓고 그 시각으로 저장한다.
    private func save(_ changed: [Row]) async {
        rows = changed.sorted { $0.time < $1.time }
        settings.setTimes(rows.map(\.time))
        await controller.updateSettings(settings)
    }

    /// 저장된 설정으로 바꾼다. 시각이 그대로인 행은 식별자를 지킨다(화면이 다시 나타날 때 행이 다시 만들어지지 않게).
    private func apply(_ stored: ReminderSettings) {
        settings = stored
        guard rows.map(\.time) != stored.times else { return }
        rows = stored.times.map { time in
            rows.first { $0.time == time } ?? makeRow(time)
        }
    }

    private func makeRows(for times: [ReminderTime]) -> [Row] {
        times.map(makeRow)
    }

    private func makeRow(_ time: ReminderTime) -> Row {
        nextRowID += 1
        return Row(id: nextRowID, time: time)
    }

    private func scheduleRevert(of rowID: Int) {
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
            pendingReverts[rowID] = nil
            revisions[rowID, default: 0] += 1
        }
        pendingReverts[rowID] = task
        lastRevert = task
    }

    /// 기기 시계의 지금 시·분.
    nonisolated static func systemCurrentTime() -> ReminderTime {
        let components = Calendar.current.dateComponents([.hour, .minute], from: Date())
        guard let time = ReminderTime(hour: components.hour ?? 0, minute: components.minute ?? 0) else {
            preconditionFailure("달력이 범위 밖의 시·분을 돌려줬다")
        }
        return time
    }
}

private enum Revert {
    /// 휠을 돌리는 동안의 값 쓰기 간격보다 길고, 놓은 뒤 되돌아가는 것이 늦게 느껴지지 않을 만큼.
    static let delayMilliseconds = 800
    static let delay = Duration.milliseconds(delayMilliseconds)
}
