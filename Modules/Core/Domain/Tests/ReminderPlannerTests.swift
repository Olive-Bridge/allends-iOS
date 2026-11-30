//
//  ReminderPlannerTests.swift
//  DomainTests
//

import Domain
import Foundation
import Testing

@Suite("ReminderPlanner")
struct ReminderPlannerTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .gmt
        return calendar
    }()

    private func day(_ string: String) throws -> LocalDate {
        try #require(LocalDate(string: string))
    }

    private func time(_ hour: Int, _ minute: Int) throws -> ReminderTime {
        try #require(ReminderTime(hour: hour, minute: minute))
    }

    private func moment(_ date: String, _ hour: Int, _ minute: Int, _ second: Int = 0) throws -> Date {
        let local = try day(date)
        return try #require(calendar.date(from: DateComponents(
            year: local.year,
            month: local.month,
            day: local.day,
            hour: hour,
            minute: minute,
            second: second
        )))
    }

    /// 시각이 꽉 찬 켜진 설정(7:00, 12:30, 21:00). 제품 기본값이 바뀌어도 기대값이 흔들리지 않게 따로 둔다.
    private func fullSettings(isEnabled: Bool = true) throws -> ReminderSettings {
        try ReminderSettings(isEnabled: isEnabled, times: [time(7, 0), time(12, 30), time(21, 0)])
    }

    private func plan(
        _ settings: ReminderSettings? = nil,
        today: String = "2026-11-29",
        now: Date,
        prayedToday: Bool = false
    ) throws -> [ReminderRequest] {
        try ReminderPlanner.plan(
            settings: settings ?? fullSettings(),
            today: day(today),
            now: now,
            prayedToday: prayedToday,
            calendar: calendar
        )
    }

    @Test("하루가 시작될 때 시각 3개면 14일 × 3개 = 42개다")
    func plan_startOfDay_fourteenDaysOfThree() throws {
        let result = try plan(now: moment("2026-11-29", 0, 0))

        #expect(result.count == 42)
        #expect(try result.first?.date == day("2026-11-29"))
        #expect(try result.last?.date == day("2026-12-12"))
    }

    @Test("오늘 기도했으면 오늘 것은 없고 내일부터 만든다")
    func plan_prayedToday_skipsToday() throws {
        let result = try plan(now: moment("2026-11-29", 6, 0), prayedToday: true)

        #expect(result.allSatisfy { $0.date != (try? day("2026-11-29")) })
        #expect(result.count == 39)
    }

    @Test("오늘 이미 지난 시각은 빼고 남은 시각만 만든다")
    func plan_pastTimes_excluded() throws {
        let result = try plan(now: moment("2026-11-29", 12, 30))
        let today = try day("2026-11-29")
        let expected = try [time(21, 0)]

        #expect(result.filter { $0.date == today }.map(\.time) == expected)
    }

    @Test("꺼져 있으면 빈 목록이다")
    func plan_disabled_isEmpty() throws {
        let settings = try fullSettings(isEnabled: false)

        #expect(try plan(settings, now: moment("2026-11-29", 0, 0)).isEmpty)
    }

    @Test("같은 시각 두 개는 하나만 만든다")
    func plan_duplicateTimes_once() throws {
        let settings = try ReminderSettings(isEnabled: true, times: [time(9, 0), time(9, 0)])

        let result = try plan(settings, now: moment("2026-11-29", 0, 0))

        #expect(result.count == 14)
    }

    @Test("자정 직전이면 아직 오지 않은 23:59 는 오늘 것으로 만든다")
    func plan_justBeforeMidnight_includesLastMinute() throws {
        let settings = try ReminderSettings(isEnabled: true, times: [time(23, 59)])

        let result = try plan(settings, now: moment("2026-11-29", 23, 58, 30))

        #expect(result.first?.identifier == "reminder.2026-11-29.2359")
    }

    @Test("자정 직후에는 새 날짜가 오늘이고 00:00 은 이미 지났다")
    func plan_justAfterMidnight_startsNewDay() throws {
        let settings = try ReminderSettings(isEnabled: true, times: [time(0, 0), time(7, 0)])

        let result = try plan(settings, today: "2026-11-30", now: moment("2026-11-30", 0, 0, 30))

        #expect(result.prefix(2).map(\.identifier) == ["reminder.2026-11-30.0700", "reminder.2026-12-01.0000"])
    }

    @Test("식별자는 접두사·날짜·시분이다")
    func identifier_format() throws {
        let request = try ReminderRequest(date: day("2026-01-05"), time: time(7, 5))

        #expect(request.identifier == "reminder.2026-01-05.0705")
    }
}
