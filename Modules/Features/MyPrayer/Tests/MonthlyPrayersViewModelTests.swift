//
//  MonthlyPrayersViewModelTests.swift
//  MyPrayerTests
//

import Domain
import DomainTesting
import Foundation
@testable import MyPrayer
import Testing

@MainActor
@Suite("MonthlyPrayersViewModel")
struct MonthlyPrayersViewModelTests {
    private let today: LocalDate
    private let records = InMemoryPrayerRecordRepository()

    init() throws {
        today = try #require(LocalDate(year: 2026, month: 12, day: 28))
    }

    @Test("만들자마자 첫 기록이 있는 달부터 보인다")
    func init_records_computesMonths() throws {
        try records.record(iso2: "KR", on: today.adding(days: -28))
        try records.record(iso2: "KR", on: today)

        let viewModel = makeViewModel()

        #expect(viewModel.months.map(\.prayedDays) == [1, 1])
        #expect(viewModel.months.map(\.dayCount) == [31, 30])
    }

    @Test("만든 뒤에 남긴 기도를 다시 읽을 때 반영한다")
    func load_recordedAfterInit_reflectsRecord() throws {
        let viewModel = makeViewModel()

        try records.record(iso2: "JP", on: today)
        viewModel.load()

        #expect(viewModel.months.map(\.prayedDays) == [1])
    }

    @Test("비율은 정수 퍼센트로 쓴다")
    func percent_roundsToInteger() {
        let month = MonthlyPrayer(month: .now, prayedDays: 10, dayCount: 31)

        #expect(PrayerFormat.percent(month).contains("32"))
    }

    @Test("기기 달력이 불기여도 달 이름은 그레고리력이다")
    func monthStyle_buddhistLocale_usesGregorianYear() throws {
        let month = try #require(
            Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12))
        )
        let style = PrayerFormat.monthStyle(locale: Locale(identifier: "ko_KR@calendar=buddhist"))

        #expect(month.formatted(style) == "2026년 12월")
    }

    private func makeViewModel() -> MonthlyPrayersViewModel {
        MonthlyPrayersViewModel(prayerRecords: records, dateProvider: StubCurrentDateProvider(today: today))
    }
}
