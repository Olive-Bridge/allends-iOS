//
//  UserNotificationReminderScheduler.swift
//  AllEnds
//

import Domain
import Foundation
import UserNotifications

/// `UNUserNotificationCenter` 로 기도 알림을 예약하는 `ReminderScheduling` 구현.
///
/// 날짜를 박은 1회 알림(`UNCalendarNotificationTrigger(repeats: false)`)을 만든다. 시각은 기기 현지 시간대로 해석된다.
/// 알림을 만들 때 나라를 모르므로 문구는 하나다.
///
/// `UNUserNotificationCenter` 는 Sendable 이 아니라 들고 있지 않고 부를 때마다 `current()` 를 읽는다.
struct UserNotificationReminderScheduler: ReminderScheduling {
    private var center: UNUserNotificationCenter {
        .current()
    }

    func authorization() async -> ReminderAuthorization {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined:
            .notDetermined
        case .denied:
            .denied
        case .authorized, .provisional, .ephemeral:
            .authorized
        @unknown default:
            .denied
        }
    }

    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            // 시스템이 묻지 못한 경우다(설정 오류 등). 허용되지 않은 것으로 다루고, 화면은 권한 상태로 안내한다.
            return false
        }
    }

    func pendingIdentifiers() async -> [String] {
        await center.pendingNotificationRequests().map(\.identifier)
    }

    func removePending(identifiers: [String]) {
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func add(_ request: ReminderRequest) async throws(ReminderSchedulingError) {
        let content = UNMutableNotificationContent()
        content.body = String(localized: "오늘의 나라를 위해 기도해요", bundle: .localizedMain)
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(
                year: request.date.year,
                month: request.date.month,
                day: request.date.day,
                hour: request.time.hour,
                minute: request.time.minute
            ),
            repeats: false
        )
        do {
            let notification = UNNotificationRequest(identifier: request.identifier, content: content, trigger: trigger)
            try await center.add(notification)
        } catch {
            throw .rejected(code: (error as NSError).code)
        }
    }
}
