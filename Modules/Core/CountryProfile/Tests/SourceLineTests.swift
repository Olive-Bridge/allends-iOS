//
//  SourceLineTests.swift
//  CountryProfileTests
//

@testable import CountryProfile
import Domain
import Foundation
import Testing

@Suite("SourceLine")
struct SourceLineTests {
    @Test("출처와 작성일이 모두 있으면 둘 다 쓴다")
    func text_출처와작성일_모두() {
        #expect(SourceLine.text(sources: ["A", "B"], date: "D") == "출처: A, B · 작성일 D")
    }

    @Test("출처만 있으면 출처만 쓴다")
    func text_출처만_출처() {
        #expect(SourceLine.text(sources: ["A"], date: nil) == "출처: A")
    }

    @Test("작성일만 있으면 작성일만 쓴다")
    func text_작성일만_작성일() {
        #expect(SourceLine.text(sources: [], date: "D") == "작성일 D")
    }

    @Test("둘 다 없으면 줄을 숨긴다")
    func text_둘다없음_nil() {
        #expect(SourceLine.text(sources: [], date: nil) == nil)
    }

    @Test("불력 지역에서도 그레고리력 날짜를 맞게 바꿔 쓴다")
    func formattedDate_태국지역_불력연도() throws {
        let date = try #require(LocalDate(year: 2026, month: 11, day: 26))

        let text = try #require(SourceLine.formattedDate(date, locale: Locale(identifier: "th_TH")))

        #expect(text.contains("2569"))
    }

    @Test(
        "그레고리력 지역은 극단 시간대에서도 날짜가 밀리지 않는다",
        arguments: ["Pacific/Kiritimati", "Etc/GMT+12"]
    )
    func formattedDate_극단시간대_같은날짜(timeZoneIdentifier: String) throws {
        let date = try #require(LocalDate(year: 2026, month: 11, day: 26))
        let timeZone = try #require(TimeZone(identifier: timeZoneIdentifier))

        let text = SourceLine.formattedDate(date, locale: Locale(identifier: "ko_KR"), timeZone: timeZone)

        #expect(text == "2026. 11. 26.")
    }
}
