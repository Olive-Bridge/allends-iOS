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

    @Test("저장된 나라 목록에서 아직 기도하지 않은 나라를 구하고 서버를 부르지 않는다")
    func load_cachedCountries_computesRemaining() async throws {
        try records.record(iso2: "KR", on: today)
        let repository = StubCountryRepository(cachedCountries: asia)
        let viewModel = makeViewModel(countries: repository)

        await viewModel.load()

        #expect(viewModel.remaining == .loaded([
            ContinentProgress(continent: .asia, totalCount: 2, remainingISO2s: ["JP"]),
        ]))
        #expect(viewModel.remainingCount == 1)
        #expect(await repository.refreshCountriesCount == 0)
    }

    @Test("저장된 나라 목록이 없으면 서버에서 받는다")
    func load_noCachedCountries_refreshes() async {
        let viewModel = makeViewModel(countries: StubCountryRepository(refreshedCountries: .success(asia)))

        await viewModel.load()

        #expect(viewModel.remainingCount == 2)
        #expect(viewModel.summary.allCountryCount == 2)
    }

    @Test("서버에서도 받지 못하면 실패이고 기도한 나라는 보인다")
    func load_refreshFails_isFailed() async throws {
        try records.record(iso2: "KR", on: today)
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.remaining == .failed)
        #expect(viewModel.countries.map(\.iso2) == ["KR"])
        #expect(viewModel.remainingCount == CountryCatalog.totalCount - 1)
    }

    @Test("실패한 뒤 다시 읽으면 목록을 받는다")
    func load_afterFailure_recovers() async {
        let repository = StubCountryRepository()
        let viewModel = makeViewModel(countries: repository)
        await viewModel.load()
        await repository.setRefreshedCountries(.success(asia))

        await viewModel.load()

        #expect(viewModel.remainingCount == 2)
        #expect(viewModel.remaining != .failed)
    }

    private let asia = ["KR", "JP"].map { CountrySummary(iso2: $0, m49Region: "asia", m49Subregion: "") }

    private func makeViewModel(
        countries: StubCountryRepository = StubCountryRepository()
    ) -> PrayedCountriesViewModel {
        PrayedCountriesViewModel(
            prayerRecords: records,
            countryRepository: countries,
            dateProvider: dates,
            calendar: calendar
        )
    }
}
