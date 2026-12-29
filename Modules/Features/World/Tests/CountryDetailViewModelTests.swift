//
//  CountryDetailViewModelTests.swift
//  WorldTests
//

import Domain
import DomainTesting
import Testing
@testable import World

@MainActor
@Suite("CountryDetailViewModel")
struct CountryDetailViewModelTests {
    private let repository = StubCountryRepository()
    private let preferences = StubAppPreferences(language: .korean)
    private let prayerRecords = InMemoryPrayerRecordRepository()
    private let pinnedCountries = InMemoryPinnedCountryRepository()
    private let today: LocalDate
    private let dates: StubCurrentDateProvider

    init() throws {
        today = try #require(LocalDate(year: 2026, month: 11, day: 29))
        dates = StubCurrentDateProvider(today: today)
    }

    @Test("서버 값을 보인다")
    func load_server_showsDetail() async {
        await repository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP")))
    }

    @Test("서버가 실패해도 저장본이 있으면 저장본을 둔다")
    func load_serverFailsWithCache_keepsCached() async {
        await repository.setCachedDetail(.sample(iso2: "JP"), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP")))
    }

    @Test("저장본도 서버도 없으면 실패다")
    func load_noCacheAndServerFails_fails() async {
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("없는 나라면 연결 실패와 구분한다")
    func load_notFound_isNotFound() async {
        await repository.setRefreshedDetail(.failure(.notFound), iso2: "ZZ")
        let viewModel = makeViewModel(iso2: "ZZ")

        await viewModel.load()

        #expect(viewModel.state == .notFound)
    }

    @Test("없는 나라가 아닌 오류는 실패다", arguments: [CountryError.unavailable, .invalidData])
    func load_otherError_fails(error: CountryError) async {
        await repository.setRefreshedDetail(.failure(error), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("서버가 없는 나라라고 해도 저장본이 있으면 저장본을 둔다")
    func load_notFoundWithCache_keepsCached() async {
        await repository.setCachedDetail(.sample(iso2: "JP"), iso2: "JP")
        await repository.setRefreshedDetail(.failure(.notFound), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP")))
    }

    @Test("화면이 사라져 취소된 읽기가 실패하면 실패 화면으로 바꾸지 않는다")
    func load_cancelledFailure_staysLoading() async {
        let viewModel = makeViewModel(iso2: "JP")
        // 테스트는 메인 액터에서 돌아 이 작업은 아래 await 전까지 시작하지 않는다. 취소가 늘 먼저 걸린다.
        let load = Task { await viewModel.load() }
        load.cancel()

        await load.value

        #expect(viewModel.state == .loading)
    }

    @Test("앱 언어가 바뀌면 새 언어로 다시 읽는다")
    func load_languageChanged_requestsNewLanguage() async {
        await repository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")
        await viewModel.load()

        preferences.setLanguage(.english)
        await viewModel.load()

        #expect(await repository.detailLanguages.last == .english)
    }

    @Test("앱 언어가 바뀐 뒤 새 언어를 받지 못하면 이전 언어 상세를 두지 않는다")
    func load_languageChangedAndFails_doesNotKeepOldLanguage() async {
        await repository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")
        await viewModel.load()

        await repository.setRefreshedDetail(.failure(.unavailable), iso2: "JP")
        preferences.setLanguage(.english)
        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    // MARK: - 기도

    @Test("기도하면 이 나라·오늘 날짜로 저장되고 기도한 상태가 된다")
    func pray_recordsTodayAndMarksPrayed() throws {
        let viewModel = makeViewModel(iso2: "JP")

        try viewModel.pray()

        #expect(prayerRecords.records() == [PrayerRecord(iso2: "JP", date: today)])
        #expect(viewModel.isPrayed)
    }

    @Test("다시 눌러도 한 번만 저장된다")
    func pray_twice_recordsOnce() throws {
        let viewModel = makeViewModel(iso2: "JP")

        try viewModel.pray()
        try viewModel.pray()

        #expect(prayerRecords.records().count == 1)
    }

    @Test("다음 날 다시 읽으면 다시 기도할 수 있다")
    func load_nextDay_isNotPrayed() async throws {
        let viewModel = makeViewModel(iso2: "JP")
        try viewModel.pray()

        dates.setToday(today.adding(days: 1))
        await viewModel.load()

        #expect(!viewModel.isPrayed)
    }

    @Test("다음 날 기기 상태만 다시 읽어도 다시 기도할 수 있다")
    func refreshDeviceState_nextDay_isNotPrayed() throws {
        let viewModel = makeViewModel(iso2: "JP")
        try viewModel.pray()

        dates.setToday(today.adding(days: 1))
        viewModel.refreshDeviceState()

        #expect(!viewModel.isPrayed)
    }

    @Test("저장하지 못하면 에러를 내고 기도하지 않은 상태로 둔다")
    func pray_saveFails_throwsAndStaysNotPrayed() {
        prayerRecords.setRecordError(.recordsUnreadable)
        let viewModel = makeViewModel(iso2: "JP")

        #expect(throws: PrayerRecordError.recordsUnreadable) { try viewModel.pray() }
        #expect(!viewModel.isPrayed)
    }

    // MARK: - 고정

    @Test("세계 탭에서 고정한 나라면 처음부터 고정 상태다")
    func init_pinnedInWorld_isPinned() {
        pinnedCountries.setPinned(["KR", "JP"])

        #expect(makeViewModel(iso2: "JP").isPinned)
    }

    @Test("고정하면 세계 탭과 같은 저장소의 맨 뒤에 붙는다")
    func togglePin_notPinned_appends() {
        pinnedCountries.setPinned(["KR"])
        let viewModel = makeViewModel(iso2: "JP")

        viewModel.togglePin()

        #expect(pinnedCountries.pinnedISO2s() == ["KR", "JP"])
        #expect(viewModel.isPinned)
    }

    @Test("고정한 나라를 누르면 고정이 풀리고 다른 나라의 순서는 그대로다")
    func togglePin_pinned_removesKeepingOrder() {
        pinnedCountries.setPinned(["KR", "JP", "MM"])
        let viewModel = makeViewModel(iso2: "JP")

        viewModel.togglePin()

        #expect(pinnedCountries.pinnedISO2s() == ["KR", "MM"])
        #expect(!viewModel.isPinned)
    }

    private func makeViewModel(iso2: String) -> CountryDetailViewModel {
        CountryDetailViewModel(
            iso2: iso2,
            countryRepository: repository,
            prayerRecords: prayerRecords,
            pinnedCountries: pinnedCountries,
            dateProvider: dates,
            preferences: preferences
        )
    }
}
