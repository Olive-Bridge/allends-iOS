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
        #expect(result.totalDays == 0 && result.monthDays == 0 && result.prayedCountryCount == 0)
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

    @Test("같은 날 여러 나라를 기도하면 일수는 1, 나라 수는 기도한 만큼이다")
    func summary_severalCountriesSameDay_countsDayOnce() throws {
        let today = try day("2026-11-29")
        let records = ["KR", "JP", "MM"].map { PrayerRecord(iso2: $0, date: today) }

        let result = try summary(records, today: "2026-11-29")

        #expect(result.totalDays == 1)
        #expect(result.monthDays == 1)
        #expect(result.prayedCountryCount == 3)
        #expect(result.streakDays == 1)
    }

    @Test("같은 기록이 두 번 들어와도 한 번으로 센다")
    func prayedCountries_duplicateRecords_countedOnce() throws {
        let record = try PrayerRecord(iso2: "KR", date: day("2026-11-29"))

        let result = PrayerStatistics.prayedCountries(records: [record, record], calendar: calendar)

        #expect(result.map(\.count) == [1])
    }

    @Test("이번 달 일수는 오늘과 같은 해·같은 달의 날만 센다")
    func summary_monthDays_countsOnlyCurrentMonth() throws {
        let records = try ["2025-12-05", "2026-11-30", "2026-12-01", "2026-12-03"].map {
            try PrayerRecord(iso2: "KR", date: day($0))
        }

        let result = try summary(records, today: "2026-12-28")

        #expect(result.monthDays == 2)
        #expect(result.totalDays == 4)
    }

    @Test("대륙별로 기도한 수와 남은 나라를 나누고 모르는 대륙은 맨 뒤에 둔다")
    func continentProgress_groupsByContinent() throws {
        let countries = [("XX", "unknown"), ("NG", "africa"), ("KR", "asia"), ("JP", "asia")].map {
            CountrySummary(iso2: $0.0, m49Region: $0.1, m49Subregion: "")
        }
        let records = try [PrayerRecord(iso2: "KR", date: day("2026-11-29"))]

        let result = PrayerStatistics.continentProgress(records: records, countries: countries)

        #expect(result.map(\.continent) == [.asia, .africa, nil])
        #expect(result.map(\.prayedCount) == [1, 0, 0])
        #expect(result.map(\.remainingISO2s) == [["JP"], ["NG"], ["XX"]])
    }

    @Test("모두 기도한 대륙은 남은 나라 없이 남긴다")
    func continentProgress_completed_keepsContinent() throws {
        let countries = [CountrySummary(iso2: "KR", m49Region: "asia", m49Subregion: "")]
        let records = try [PrayerRecord(iso2: "KR", date: day("2026-11-29"))]

        let result = PrayerStatistics.continentProgress(records: records, countries: countries)

        #expect(result == [ContinentProgress(continent: .asia, totalCount: 1, remainingISO2s: [])])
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

    @Test("첫 기록이 있는 달부터 이번 달까지 최근 달 순이고, 빠진 달은 0일이다")
    func monthlyPrayers_fillsMonthsFromFirstRecord() throws {
        let records = try ["2026-11-30", "2027-01-01", "2027-01-31", "2027-02-01"].map {
            try PrayerRecord(iso2: "KR", date: day($0))
        }

        let result = try monthlyPrayers(records, today: "2027-02-10")

        let months = result.map { LocalDate(date: $0.month, calendar: calendar).string }
        #expect(months == ["2027-02-01", "2027-01-01", "2026-12-01", "2026-11-01"])
        #expect(result.map(\.prayedDays) == [1, 2, 0, 1])
        #expect(result.map(\.dayCount) == [28, 31, 31, 30])
    }

    @Test("윤년 2월은 29일이다")
    func monthlyPrayers_leapFebruary_has29Days() throws {
        #expect(try monthlyPrayers([], today: "2028-02-29").map(\.dayCount) == [29])
    }

    @Test("같은 날 여러 나라를 기도해도 하루로 센다")
    func monthlyPrayers_severalCountriesSameDay_countsDayOnce() throws {
        let today = try day("2026-12-10")
        let records = ["KR", "JP"].map { PrayerRecord(iso2: $0, date: today) }

        #expect(try monthlyPrayers(records, today: "2026-12-10").map(\.prayedDays) == [1])
    }

    @Test("기록이 없으면 이번 달만 0일로 준다")
    func monthlyPrayers_empty_returnsCurrentMonth() throws {
        let result = try monthlyPrayers([], today: "2026-12-28")

        #expect(result.map(\.prayedDays) == [0])
        #expect(result.map(\.fraction) == [0])
    }

    private func monthlyPrayers(_ records: [PrayerRecord], today: String) throws -> [MonthlyPrayer] {
        try PrayerStatistics.monthlyPrayers(records: records, today: day(today), calendar: calendar)
    }

    @Test("기기 달력이 그레고리력이 아니어도 같은 날짜를 준다", arguments: [Calendar.Identifier.buddhist, .japanese])
    func dates_nonGregorianDeviceCalendar_matchGregorian(identifier: Calendar.Identifier) throws {
        var device = Calendar(identifier: identifier)
        device.timeZone = calendar.timeZone
        let today = try day("2026-12-28")
        let records = [PrayerRecord(iso2: "KR", date: today)]

        let summary = PrayerStatistics.summary(records: records, today: today, allCountryCount: 197, calendar: device)
        let countries = PrayerStatistics.prayedCountries(records: records, calendar: device)
        let months = PrayerStatistics.monthlyPrayers(records: records, today: today, calendar: device)

        #expect(LocalDate(date: summary.today, calendar: calendar) == today)
        #expect(countries.map { LocalDate(date: $0.lastPrayedAt, calendar: calendar) } == [today])
        #expect(try months.map { LocalDate(date: $0.month, calendar: calendar) } == [day("2026-12-01")])
    }
}
