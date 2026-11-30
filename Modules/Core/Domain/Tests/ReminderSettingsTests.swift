//
//  ReminderSettingsTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("ReminderSettings")
struct ReminderSettingsTests {
    private func time(_ hour: Int, _ minute: Int) throws -> ReminderTime {
        try #require(ReminderTime(hour: hour, minute: minute))
    }

    @Test("기본값은 켜짐이고 오전 9시·낮 12시·오후 9시다")
    func default_enabledWithThreeTimes() throws {
        #expect(ReminderSettings.default.isEnabled)
        #expect(try ReminderSettings.default.times == [time(9, 0), time(12, 0), time(21, 0)])
    }

    @Test("이른 순서로 놓고, 중복은 하나만 남기고, 3개를 넘으면 늦은 시각을 버린다")
    func init_normalizesTimes() throws {
        let settings = try ReminderSettings(
            isEnabled: true,
            times: [time(12, 0), time(9, 0), time(9, 0), time(11, 0), time(10, 0)]
        )

        #expect(try settings.times == [time(9, 0), time(10, 0), time(11, 0)])
    }

    @Test("시각을 더하면 고른 시각을 더하고 이른 순서로 놓는다")
    func addTime_free_insertsSorted() throws {
        var settings = try ReminderSettings(isEnabled: true, times: [time(21, 0)])

        try settings.addTime(preferring: time(14, 37))

        #expect(try settings.times == [time(14, 37), time(21, 0)])
    }

    @Test("고른 시각이 이미 있으면 1시간씩 뒤로 미룬다")
    func addTime_taken_movesLaterByHour() throws {
        var settings = try ReminderSettings(isEnabled: true, times: [time(14, 0), time(15, 0)])

        try settings.addTime(preferring: time(14, 0))

        #expect(try settings.times == [time(14, 0), time(15, 0), time(16, 0)])
    }

    @Test("미루다 자정을 넘으면 0시부터 센다")
    func addTime_pastMidnight_wraps() throws {
        var settings = try ReminderSettings(isEnabled: true, times: [time(23, 30)])

        try settings.addTime(preferring: time(23, 30))

        #expect(try settings.times == [time(0, 30), time(23, 30)])
    }

    @Test("꽉 찼으면 더하지 않는다")
    func addTime_full_unchanged() throws {
        let full = try ReminderSettings(isEnabled: true, times: [time(9, 0), time(12, 0), time(21, 0)])
        var settings = full

        try settings.addTime(preferring: time(8, 0))

        #expect(settings == full)
    }

    @Test("범위 밖의 시·분은 만들지 않는다")
    func reminderTime_outOfRange_isNil() {
        #expect(ReminderTime(hour: 24, minute: 0) == nil)
        #expect(ReminderTime(hour: 0, minute: 60) == nil)
    }
}
