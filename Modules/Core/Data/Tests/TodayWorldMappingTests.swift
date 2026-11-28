//
//  TodayWorldMappingTests.swift
//  DataTests
//

@testable import Data
import Domain
import Foundation
import Networking
import Testing

@Suite("오늘의 나라·세계 현황 매핑")
struct TodayWorldMappingTests {
    @Test("오늘 응답의 날짜를 LocalDate 로 바꾼다")
    func today_ok_parsesDate() throws {
        let today = try ResponseFixtures.today(date: "2026-11-29").toDomain()

        #expect(today.date == LocalDate(year: 2026, month: 11, day: 29))
    }

    @Test("오늘 응답의 날짜 형식이 틀리면 invalidData")
    func today_badDate_throwsInvalidData() {
        #expect(throws: TodayError.invalidData) {
            try ResponseFixtures.today(date: "2026/11/29").toDomain()
        }
    }

    @Test("세계 현황의 기독교인 비율을 Decimal 로 바꾼다")
    func world_ok_parsesPercent() throws {
        let world = try ResponseFixtures.world(christianPct: "32.1").toDomain()

        #expect(world.christianPercent == Decimal(string: "32.1", locale: Locale(identifier: "en_US_POSIX")))
    }

    @Test("세계 현황 비율을 해석하지 못하면 invalidData")
    func world_badPercent_throwsInvalidData() {
        #expect(throws: WorldError.invalidData) {
            try ResponseFixtures.world(christianPct: "N/A").toDomain()
        }
    }
}
