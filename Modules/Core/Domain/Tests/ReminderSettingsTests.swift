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

    @Test("기본값은 켜짐이고 시각 3개다")
    func default_enabledWithThreeTimes() {
        #expect(ReminderSettings.default.isEnabled)
        #expect(ReminderSettings.default.times.count == 3)
    }

    @Test("중복은 처음 것만 남기고 3개를 넘으면 뒤를 버린다")
    func init_normalizesTimes() throws {
        let settings = try ReminderSettings(
            isEnabled: true,
            times: [time(9, 0), time(9, 0), time(10, 0), time(11, 0), time(12, 0)]
        )

        #expect(try settings.times == [time(9, 0), time(10, 0), time(11, 0)])
    }

    @Test("시각을 더하면 아직 없는 첫 후보를 더한다")
    func addNextTime_picksUnusedCandidate() throws {
        var settings = try ReminderSettings(isEnabled: true, times: [time(6, 0)])

        settings.addNextTime()

        #expect(try settings.times == [time(6, 0), time(15, 0)])
    }

    @Test("꽉 찼으면 더하지 않는다")
    func addNextTime_full_unchanged() {
        var settings = ReminderSettings.default

        settings.addNextTime()

        #expect(settings == .default)
    }

    @Test("범위 밖의 시·분은 만들지 않는다")
    func reminderTime_outOfRange_isNil() {
        #expect(ReminderTime(hour: 24, minute: 0) == nil)
        #expect(ReminderTime(hour: 0, minute: 60) == nil)
    }
}
