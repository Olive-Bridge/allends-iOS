//
//  LocalDateTests.swift
//  DomainTests
//

import Domain
import Foundation
import Testing

@Suite("LocalDate")
struct LocalDateTests {
    @Test("yyyy-MM-dd 문자열은 같은 문자열로 되돌아온다")
    func string_roundTrips() throws {
        let date = try #require(LocalDate(string: "2026-03-05"))

        #expect(date.string == "2026-03-05")
    }

    @Test("형식이 다르거나 달력에 없는 날짜는 nil", arguments: [
        "2026-3-05", "2026/03/05", "20260305", "2026-02-30", "2026-13-01", "２０２６-03-05", "2026-03-05T00:00", "",
    ])
    func initString_invalid_returnsNil(string: String) {
        #expect(LocalDate(string: string) == nil)
    }

    @Test("월말에 하루를 더하면 다음 달 1일이다")
    func addingDays_endOfMonth_movesToNextMonth() throws {
        let date = try #require(LocalDate(string: "2026-01-31"))

        #expect(date.adding(days: 1).string == "2026-02-01")
    }

    @Test("윤년 2월 28일 다음은 29일이다")
    func addingDays_leapYear_includesFebruary29() throws {
        let date = try #require(LocalDate(string: "2028-02-28"))

        #expect(date.adding(days: 1).string == "2028-02-29")
    }

    @Test("평년 2월 28일 다음은 3월 1일이다")
    func addingDays_commonYear_skipsFebruary29() throws {
        let date = try #require(LocalDate(string: "2026-02-28"))

        #expect(date.adding(days: 1).string == "2026-03-01")
    }

    @Test("음수를 더하면 앞 날짜다")
    func addingDays_negative_movesBackward() throws {
        let date = try #require(LocalDate(string: "2026-01-01"))

        #expect(date.adding(days: -1).string == "2025-12-31")
    }

    @Test("같은 시각이라도 달력의 시간대에 따라 날짜가 다르다")
    func initDate_usesCalendarTimeZone() throws {
        // 2026-11-28 15:30 UTC 는 서울(UTC+9)에서 11월 29일이다.
        let instant = Date(timeIntervalSince1970: 1_795_879_800)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Asia/Seoul"))

        #expect(LocalDate(date: instant, calendar: calendar).string == "2026-11-29")
    }

    @Test("이른 날짜가 작다")
    func comparable_earlierIsLess() throws {
        let earlier = try #require(LocalDate(string: "2026-12-31"))
        let later = try #require(LocalDate(string: "2027-01-01"))

        #expect(earlier < later)
    }

    @Test("Codable 은 yyyy-MM-dd 문자열 하나로 저장한다")
    func codable_encodesAsString() throws {
        let date = try #require(LocalDate(string: "2026-11-28"))

        let data = try JSONEncoder().encode(date)

        #expect(String(bytes: data, encoding: .utf8) == "\"2026-11-28\"")
    }
}
