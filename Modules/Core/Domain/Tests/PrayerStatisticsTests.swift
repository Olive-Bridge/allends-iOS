//
//  PrayerStatisticsTests.swift
//  DomainTests
//

import Domain
import Foundation
import Testing

@Suite("PrayerStatistics")
struct PrayerStatisticsTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .gmt
        return calendar
    }()

    private func day(_ string: String) throws -> LocalDate {
        try #require(LocalDate(string: string))
    }

    private func summary(_ records: [PrayerRecord], today: String) throws -> PrayerSummary {
        try PrayerStatistics.summary(records: records, today: day(today), allCountryCount: 197, calendar: calendar)
    }

    @Test("기록이 없으면 모든 수치가 0 이고 오늘만 기도 전이다")
    func summary_empty_isZero() throws {
        let result = try summary([], today: "2026-11-29")

        #expect(result.streakDays == 0)
        #expect(result.totalDays == 0 && result.totalCount == 0 && result.prayedCountryCount == 0)
        #expect(result.recentDays == Array(repeating: .beforeStart, count: 6) + [.notPrayed])
        #expect(result.allCountryCount == 197)
    }

    @Test("오늘만 기도했으면 연속 1일이고 앞의 날은 시작 전이다")
    func summary_todayOnly_streakOne() throws {
        let result = try summary([PrayerRecord(iso2: "KR", date: day("2026-11-29"))], today: "2026-11-29")

        #expect(result.streakDays == 1)
        #expect(result.recentDays == Array(repeating: .beforeStart, count: 6) + [.prayed])
    }

    @Test("어제까지 이어지고 오늘 기록이 없으면 연속 기록이 유지된다")
    func summary_untilYesterday_keepsStreak() throws {
        let records = try ["2026-11-26", "2026-11-27", "2026-11-28"].map { try PrayerRecord(iso2: "KR", date: day($0)) }

        let result = try summary(records, today: "2026-11-29")

        #expect(result.streakDays == 3)
        #expect(result.recentDays.suffix(4) == [.prayed, .prayed, .prayed, .notPrayed])
    }

    @Test("그저께에서 끊겼으면 연속 기록은 0 이다")
    func summary_brokenBeforeYesterday_streakZero() throws {
        let records = try [PrayerRecord(iso2: "KR", date: day("2026-11-27"))]

        let result = try summary(records, today: "2026-11-29")

        #expect(result.streakDays == 0)
        #expect(result.recentDays.suffix(3) == [.prayed, .notPrayed, .notPrayed])
    }

    @Test("같은 날 여러 나라를 기도하면 일수는 1, 횟수는 나라 수다")
    func summary_severalCountriesSameDay_countsDayOnce() throws {
        let today = try day("2026-11-29")
        let records = ["KR", "JP", "MM"].map { PrayerRecord(iso2: $0, date: today) }

        let result = try summary(records, today: "2026-11-29")

        #expect(result.totalDays == 1)
        #expect(result.totalCount == 3)
        #expect(result.prayedCountryCount == 3)
        #expect(result.streakDays == 1)
    }

    @Test("같은 기록이 두 번 들어와도 한 번으로 센다")
    func summary_duplicateRecords_countedOnce() throws {
        let record = try PrayerRecord(iso2: "KR", date: day("2026-11-29"))

        let result = try summary([record, record], today: "2026-11-29")

        #expect(result.totalCount == 1)
    }

    @Test("최근 7일에서 첫 기록 이전은 시작 전, 이후 빠진 날은 기도하지 않은 날이다")
    func summary_recentDays_marksBeforeStart() throws {
        let records = try ["2026-11-25", "2026-11-27"].map { try PrayerRecord(iso2: "KR", date: day($0)) }

        let result = try summary(records, today: "2026-11-29")

        #expect(result.recentDays == [.beforeStart, .beforeStart, .prayed, .notPrayed, .prayed, .notPrayed, .notPrayed])
    }

    @Test("월말을 넘어 이어진 연속 기록을 센다")
    func summary_acrossMonthEnd_countsStreak() throws {
        let records = try ["2026-11-30", "2026-12-01"].map { try PrayerRecord(iso2: "KR", date: day($0)) }

        let result = try summary(records, today: "2026-12-01")

        #expect(result.streakDays == 2)
    }

    @Test("윤년 2월 29일을 넘어 이어진 연속 기록을 센다")
    func summary_acrossLeapDay_countsStreak() throws {
        let records = try ["2028-02-28", "2028-02-29", "2028-03-01"].map { try PrayerRecord(iso2: "KR", date: day($0)) }

        let result = try summary(records, today: "2028-03-01")

        #expect(result.streakDays == 3)
    }

    @Test("요약의 오늘은 달력에서 같은 날짜다")
    func summary_today_isSameCalendarDay() throws {
        let result = try summary([], today: "2026-11-29")

        #expect(try LocalDate(date: result.today, calendar: calendar) == day("2026-11-29"))
    }

    @Test("나라별 횟수와 마지막 날을 마지막 날이 늦은 순으로 준다")
    func prayedCountries_groupsByCountry() throws {
        let records = try [
            PrayerRecord(iso2: "KR", date: day("2026-11-20")),
            PrayerRecord(iso2: "KR", date: day("2026-11-28")),
            PrayerRecord(iso2: "JP", date: day("2026-11-29")),
        ]

        let result = PrayerStatistics.prayedCountries(records: records, calendar: calendar)

        #expect(result.map(\.iso2) == ["JP", "KR"])
        #expect(result.map(\.count) == [1, 2])
        let lastDays = result.map { LocalDate(date: $0.lastPrayedAt, calendar: calendar) }
        #expect(try lastDays == [day("2026-11-29"), day("2026-11-28")])
    }

    @Test("마지막 날이 같으면 나라 코드 순이다")
    func prayedCountries_sameLastDay_sortsByCode() throws {
        let today = try day("2026-11-29")
        let records = ["MM", "JP", "KR"].map { PrayerRecord(iso2: $0, date: today) }

        let result = PrayerStatistics.prayedCountries(records: records, calendar: calendar)

        #expect(result.map(\.iso2) == ["JP", "KR", "MM"])
    }
}
