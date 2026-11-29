//
//  MyPrayerViewModelTests.swift
//  MyPrayerTests
//

import Domain
import DomainTesting
import Foundation
@testable import MyPrayer
import Testing

@MainActor
@Suite("MyPrayerViewModel")
struct MyPrayerViewModelTests {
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

    @Test("기도 기록으로 요약을 계산한다")
    func load_records_computesSummary() async throws {
        try records.record(iso2: "KR", on: today.adding(days: -1))
        try records.record(iso2: "JP", on: today)
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.summary.streakDays == 2)
        #expect(viewModel.summary.totalCount == 2)
        #expect(viewModel.summary.prayedCountryCount == 2)
    }

    @Test("만든 뒤에 남긴 기도를 나타날 때 반영한다")
    func load_recordedAfterInit_reflectsRecord() async throws {
        let viewModel = makeViewModel()

        try records.record(iso2: "KR", on: today)
        await viewModel.load()

        #expect(viewModel.summary.totalCount == 1)
    }

    @Test("분모는 저장된 나라 목록의 수다")
    func load_cachedCountries_usesListCount() async {
        let countries = StubCountryRepository(cachedCountries: ["KR", "JP", "MM"].map {
            CountrySummary(iso2: $0, m49Region: "Asia", m49Subregion: "")
        })
        let viewModel = makeViewModel(countries: countries)

        await viewModel.load()

        #expect(viewModel.summary.allCountryCount == 3)
    }

    @Test("저장된 나라 목록이 없으면 분모는 전체 나라 수다")
    func load_noCachedCountries_usesCatalogCount() async {
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.summary.allCountryCount == CountryCatalog.totalCount)
    }

    @Test("저장된 나라 목록이 비어 있으면 분모는 전체 나라 수다")
    func load_emptyCachedCountries_usesCatalogCount() async {
        let viewModel = makeViewModel(countries: StubCountryRepository(cachedCountries: []))

        await viewModel.load()

        #expect(viewModel.summary.allCountryCount == CountryCatalog.totalCount)
    }

    @Test("나타날 때 알림 권한도 다시 읽어 iOS 설정에서 끈 것을 반영한다")
    func load_reminderDenied_showsPermissionNotice() async {
        let reminders = StubReminderController(authorization: .authorized)
        let viewModel = makeViewModel(reminders: reminders)
        await viewModel.load()
        reminders.currentAuthorization = .denied

        await viewModel.load()

        #expect(viewModel.reminder.showsPermissionNotice)
    }

    private func makeViewModel(
        countries: StubCountryRepository = StubCountryRepository(),
        reminders: StubReminderController = StubReminderController()
    ) -> MyPrayerViewModel {
        MyPrayerViewModel(
            prayerRecords: records,
            countryRepository: countries,
            dateProvider: dates,
            reminders: reminders,
            calendar: calendar
        )
    }
}
