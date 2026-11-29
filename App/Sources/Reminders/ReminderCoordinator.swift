//
//  ReminderCoordinator.swift
//  AllEnds
//

import Diagnostics
import Domain
import Foundation

/// 기도 알림 예약을 설정·기도 기록과 맞춘다.
///
/// 나의 기도의 알림 화면에는 `ReminderControlling` 으로 넘긴다.
///
/// 기존 기도 알림(`reminder.` 접두사)을 모두 지우고 `ReminderPlanner` 의 계획대로 다시 등록한다.
/// 다른 알림(접두사 밖)은 건드리지 않는다. 부르는 시점: 앱이 나타나 게이트가 앱을 막지 않는다고 판정한 뒤
/// (`start()`, `AllEndsApp`), 앱 활성화·자정, 알림 설정 변경, 기도 저장.
///
/// 다시 예약하는 중간에 다른 호출이 끼면 오래된 계획이 새 계획 위에 쓰일 수 있어, 호출을 차례로 실행한다.
/// 계획은 차례가 왔을 때 그 시점의 설정·기록으로 계산한다.
@MainActor
final class ReminderCoordinator: ReminderControlling {
    private let settingsRepository: any ReminderSettingsRepository
    private let scheduler: any ReminderScheduling
    private let prayerRecords: any PrayerRecordRepository
    private let dateProvider: any CurrentDateProviding
    private let reporter: any DiagnosticReporting
    private let now: () -> Date
    private let calendar: () -> Calendar
    /// `false` 면 아무것도 하지 않는다. 앱 테스트가 앱을 호스트로 띄울 때 권한을 묻거나 알림을 만들지 않게 한다.
    private let isEnabled: Bool
    /// 마지막으로 줄을 세운 다시 예약. 다음 호출은 이것이 끝난 뒤 실행한다.
    /// 밖에서는 **테스트만** 읽는다(기도 저장이 시작한 다시 예약이 끝나기를 기다릴 때). 운영 코드는 `reschedule()` 을 기다린다.
    private(set) var lastReschedule: Task<Void, Never>?
    private var hasStarted = false

    /// - Parameters:
    ///   - now: 오늘 이미 지난 시각을 빼는 기준 시각.
    ///   - calendar: 예약 날짜·시각을 해석할 달력. 기기 시간대를 부를 때마다 읽어야 한다.
    init(
        settingsRepository: any ReminderSettingsRepository,
        scheduler: any ReminderScheduling,
        prayerRecords: any PrayerRecordRepository,
        dateProvider: any CurrentDateProviding,
        reporter: any DiagnosticReporting,
        now: @escaping () -> Date = Date.init,
        calendar: @escaping () -> Calendar,
        isEnabled: Bool = true
    ) {
        self.settingsRepository = settingsRepository
        self.scheduler = scheduler
        self.prayerRecords = prayerRecords
        self.dateProvider = dateProvider
        self.reporter = reporter
        self.now = now
        self.calendar = calendar
        self.isEnabled = isEnabled
    }

    /// 앱이 나타나 게이트가 앱을 막지 않는다고 판정한 뒤(강제 업데이트 중이면 풀린 뒤) 한 번.
    /// 알림이 켜져 있고 권한을 아직 묻지 않았으면 묻고, 예약을 맞춘다. 두 번째 호출부터는 아무것도 하지 않는다.
    ///
    /// 첫 안내 화면이 없고 알림 기본값이 켜짐이라 이때가 권한을 묻는 유일한 시점이다. 같은 권한을 긴급 푸시도 쓴다.
    func start() async {
        guard isEnabled, !hasStarted else { return }
        hasStarted = true
        if settingsRepository.settings().isEnabled, await scheduler.authorization() == .notDetermined {
            _ = await scheduler.requestAuthorization()
        }
        await reschedule()
    }

    /// 기존 기도 알림을 지우고 지금 설정·기록으로 다시 등록한다. 앞선 호출이 끝난 뒤 실행한다.
    func reschedule() async {
        guard isEnabled else { return }
        let previous = lastReschedule
        let task = Task {
            await previous?.value
            await self.performReschedule()
        }
        lastReschedule = task
        await task.value
    }

    func settings() -> ReminderSettings {
        settingsRepository.settings()
    }

    func authorization() async -> ReminderAuthorization {
        await scheduler.authorization()
    }

    /// 권한을 묻는다. 허용했으면 지금 설정대로 알림을 만든다(권한이 없을 때는 등록하지 않았다).
    func requestAuthorization() async -> ReminderAuthorization {
        _ = await scheduler.requestAuthorization()
        let authorization = await scheduler.authorization()
        await reschedule()
        return authorization
    }

    /// 설정을 저장하고 바로 다시 예약한다.
    func updateSettings(_ settings: ReminderSettings) async {
        settingsRepository.setSettings(settings)
        await reschedule()
    }

    private func performReschedule() async {
        let existing = await scheduler.pendingIdentifiers().filter { $0.hasPrefix(ReminderRequest.identifierPrefix) }
        scheduler.removePending(identifiers: existing)
        guard await scheduler.authorization() == .authorized else { return }

        let today = dateProvider.today()
        let plan = ReminderPlanner.plan(
            settings: settingsRepository.settings(),
            today: today,
            now: now(),
            prayedToday: prayerRecords.records().contains { $0.date == today },
            calendar: calendar()
        )
        for request in plan {
            do {
                try await scheduler.add(request)
            } catch {
                // 하나가 거절되면 나머지도 같은 이유일 가능성이 높다. 보고하고 다음 시점에 다시 맞춘다.
                reporter.report(Self.failure(error))
                return
            }
        }
    }

    /// 기기 안 실패라 operation ID 와 request ID 는 없다. 형식은 `타입.case` 이고, 시스템 오류 코드를 싣는다
    /// (대기 한도 초과인지 권한 문제인지 가른다).
    private static func failure(_ error: ReminderSchedulingError) -> DiagnosticFailure {
        switch error {
        case let .rejected(code):
            DiagnosticFailure(
                operationID: nil,
                errorType: "\(Report.errorType).\(Report.rejected)",
                errorCode: code,
                summary: Report.rejected,
                requestID: nil
            )
        }
    }
}

private enum Report {
    static let errorType = "ReminderSchedulingError"
    static let rejected = "rejected"
}
