//
//  PrayedCountriesViewModelTests.swift
//  MyPrayerTests
//

import Domain
import DomainTesting
import Foundation
@testable import MyPrayer
import Testing

@MainActor
@Suite("PrayedCountriesViewModel")
struct PrayedCountriesViewModelTests {
    private let today: LocalDate
    private let dates: StubCurrentDateProvider
    private let records = InMemoryPrayerRecordRepository()
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .gmt
        return calendar
    }()

    init() throws {
        today = try #require(LocalDate(year: 2026, month: 11, day: 29))
        dates = StubCurrentDateProvider(today: today)
    }

    @Test("나라별 기도 횟수를 계산한다")
    func load_records_groupsByCountry() async throws {
        try records.record(iso2: "KR", on: today.adding(days: -1))
        try records.record(iso2: "KR", on: today)
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.countries.map(\.iso2) == ["KR"])
        #expect(viewModel.countries.map(\.count) == [2])
    }

    @Test("만든 뒤에 남긴 기도를 나타날 때 반영한다")
    func load_recordedAfterInit_reflectsRecord() async throws {
        let viewModel = makeViewModel()

        try records.record(iso2: "JP", on: today)
        await viewModel.load()

        #expect(viewModel.countries.map(\.iso2) == ["JP"])
        #expect(viewModel.summary.prayedCountryCount == 1)
    }

    private func makeViewModel() -> PrayedCountriesViewModel {
        PrayedCountriesViewModel(
            prayerRecords: records,
            countryRepository: StubCountryRepository(),
            dateProvider: dates,
            calendar: calendar
        )
    }
}
