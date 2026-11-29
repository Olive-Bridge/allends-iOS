//
//  ReminderPlanner.swift
//  Domain
//

import Foundation

/// 오늘부터 며칠 치 기도 알림을 계산한다.
///
/// 반복 알림으로는 "기도한 날만 건너뛰기"를 할 수 없어 날짜를 박은 1회 알림을 미리 만든다.
/// 앱당 대기 알림 한도가 64개라 시각 3개 × 14일 = 42개로 둔다. 14일 넘게 앱을 열지 않으면 알림이 끊긴다.
public enum ReminderPlanner {
    /// 미리 만드는 날 수(오늘 포함).
    public static let defaultDays = 14

    /// - Parameters:
    ///   - today: 기기 현지의 오늘. `now` 와 같은 날이어야 한다.
    ///   - now: 오늘 이미 지난 시각을 빼는 기준.
    ///   - prayedToday: 오늘 기도했으면 오늘 남은 알림을 만들지 않는다.
    ///   - calendar: 날짜·시각을 시점으로 바꿀 달력(기기 시간대).
    /// - Returns: 날짜·시각 순. 꺼져 있으면 빈 목록.
    public static func plan(
        settings: ReminderSettings,
        today: LocalDate,
        now: Date,
        prayedToday: Bool,
        calendar: Calendar,
        days: Int = defaultDays
    ) -> [ReminderRequest] {
        guard settings.isEnabled, days > 0 else { return [] }
        let times = Set(settings.times).sorted()
        return (0 ..< days).flatMap { offset -> [ReminderRequest] in
            let date = today.adding(days: offset)
            guard offset > 0 else {
                guard !prayedToday else { return [] }
                return times
                    .filter { time in fireDate(date: date, time: time, calendar: calendar).map { $0 > now } ?? false }
                    .map { ReminderRequest(date: date, time: $0) }
            }
            return times.map { ReminderRequest(date: date, time: $0) }
        }
    }

    private static func fireDate(date: LocalDate, time: ReminderTime, calendar: Calendar) -> Date? {
        calendar.date(from: DateComponents(
            year: date.year,
            month: date.month,
            day: date.day,
            hour: time.hour,
            minute: time.minute
        ))
    }
}
