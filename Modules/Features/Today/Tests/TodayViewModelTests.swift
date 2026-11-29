//
//  TodayViewModelTests.swift
//  TodayTests
//

import Domain
import DomainTesting
import Foundation
import os
import Testing
@testable import Today

@MainActor
@Suite("TodayViewModel")
struct TodayViewModelTests {
    private let today: LocalDate
    private let tomorrow: LocalDate
    private let dates: StubCurrentDateProvider
    private let todayRepository = StubTodayRepository()
    private let countryRepository = StubCountryRepository()
    private let preferences = StubAppPreferences(language: .korean)
    private let prayerRecords = InMemoryPrayerRecordRepository()
    private let clock = TestClock()

    init() throws {
        today = try #require(LocalDate(year: 2026, month: 11, day: 29))
        tomorrow = today.adding(days: 1)
        dates = StubCurrentDateProvider(today: today)
    }

    @Test("저장본이 있으면 먼저 보이고 서버 값으로 바꾼다")
    func load_cachedThenServer_showsServerDetail() async {
        await givenCached("KR")
        let fresh = Self.detail("KR", sources: ["서버"])
        await givenServer("KR", detail: fresh)
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .loaded(fresh, date: today))
    }

    @Test("서버를 기다리는 동안 저장본을 보인다")
    func load_whileWaitingForServer_showsCached() async {
        await givenCached("KR")
        await givenServer("KR", detail: Self.detail("KR", sources: ["서버"]))
        let viewModel = makeViewModel()
        let observed = OSAllocatedUnfairLock<TodayViewModel.State?>(initialState: nil)
        await todayRepository.setOnRefresh {
            let state = await viewModel.state
            observed.withLock { $0 = state }
        }

        await viewModel.load()

        #expect(observed.withLock { $0 } == .loaded(.sample(iso2: "KR"), date: today))
    }

    @Test("서버의 나라가 저장본과 다르면 서버의 나라로 바꾼다")
    func load_serverCountryDiffers_showsServerCountry() async {
        await givenCached("KR")
        await givenServer("JP", detail: .sample(iso2: "JP"))
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP"), date: today))
    }

    @Test("서버가 실패해도 저장본이 있으면 저장본을 둔다")
    func load_serverFailsWithCache_keepsCached() async {
        await givenCached("KR")
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "KR"), date: today))
    }

    @Test("서버가 실패하고 저장본도 없으면 실패 화면이다")
    func load_serverFailsWithoutCache_fails() async {
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("화면이 사라져 취소된 읽기가 실패하면 실패 화면으로 바꾸지 않는다")
    func load_cancelledFailure_staysLoading() async {
        let viewModel = makeViewModel()
        // 테스트는 메인 액터에서 돌아 이 작업은 아래 await 전까지 시작하지 않는다. 취소가 늘 먼저 걸린다.
        let load = Task { await viewModel.load() }
        load.cancel()

        await load.value

        #expect(viewModel.state == .loading)
    }

    @Test("상세만 실패하면 서버가 고른 나라의 저장본을 쓴다")
    func load_detailFails_usesCachedDetailOfServerCountry() async {
        await todayRepository.setRefreshed(.success(Self.country("JP", on: today)), on: today)
        await countryRepository.setCachedDetail(.sample(iso2: "JP"), iso2: "JP")
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP"), date: today))
    }

    @Test("날짜가 바뀌면 새 날짜로 다시 읽는다")
    func load_dateChanged_readsNewDate() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        await todayRepository.setRefreshed(.success(Self.country("JP", on: tomorrow)), on: tomorrow)
        await countryRepository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel()
        await viewModel.load()

        dates.setToday(tomorrow)
        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP"), date: tomorrow))
    }

    @Test("날짜가 바뀌었는데 새 날짜를 받지 못하면 어제 나라를 두지 않는다")
    func load_dateChangedAndFails_doesNotKeepYesterday() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        dates.setToday(tomorrow)
        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("언어가 바뀐 뒤 새 언어를 받지 못하면 이전 언어 상세를 두지 않는다")
    func load_languageChangedAndFails_doesNotKeepOldLanguage() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        await todayRepository.setRefreshed(.failure(.unavailable), on: today)
        preferences.setLanguage(.english)
        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("방금 받은 날짜·언어면 서버를 다시 부르지 않는다")
    func load_recentlyRefreshed_skipsServer() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        clock.advance(by: 9 * 60)
        await viewModel.load()

        #expect(await todayRepository.refreshRequests == [today])
    }

    @Test("간격이 지나면 서버를 다시 부른다")
    func load_afterInterval_refreshesAgain() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        clock.advance(by: 10 * 60)
        await viewModel.load()

        #expect(await todayRepository.refreshRequests == [today, today])
    }

    @Test("기기 시계를 되돌리면 받은 지 얼마 안 됐어도 서버를 다시 부른다")
    func load_clockMovedBack_refreshesAgain() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        clock.advance(by: -60)
        await viewModel.load()

        #expect(await todayRepository.refreshRequests == [today, today])
    }

    @Test("상세를 저장본으로 대신했으면 간격 안이어도 서버를 다시 부른다")
    func load_detailFromCache_refreshesAgainWithinInterval() async {
        await todayRepository.setRefreshed(.success(Self.country("JP", on: today)), on: today)
        await countryRepository.setCachedDetail(.sample(iso2: "JP"), iso2: "JP")
        let viewModel = makeViewModel()
        await viewModel.load()

        clock.advance(by: 60)
        await viewModel.load()

        #expect(await todayRepository.refreshRequests == [today, today])
    }

    @Test("언어가 바뀌면 간격과 관계없이 서버를 부른다")
    func load_languageChanged_refreshesImmediately() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        preferences.setLanguage(.english)
        await viewModel.load()

        #expect(await todayRepository.refreshRequests == [today, today])
    }

    @Test("상세는 앱 언어로 요청한다")
    func load_requestsDetailInAppLanguage() async {
        preferences.setLanguage(.french)
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(await countryRepository.detailLanguages == [.french])
    }

    // MARK: - 준비

    private func makeViewModel() -> TodayViewModel {
        TodayViewModel(
            todayRepository: todayRepository,
            countryRepository: countryRepository,
            prayerRecords: prayerRecords,
            dateProvider: dates,
            preferences: preferences,
            now: { [clock] in clock.now }
        )
    }

    private func givenCached(_ iso2: String) async {
        await todayRepository.setCached(Self.country(iso2, on: today), on: today)
        await countryRepository.setCachedDetail(.sample(iso2: iso2), iso2: iso2)
    }

    private func givenServer(_ iso2: String, detail: CountryDetail) async {
        await todayRepository.setRefreshed(.success(Self.country(iso2, on: today)), on: today)
        await countryRepository.setRefreshedDetail(.success(detail), iso2: iso2)
    }

    /// 샘플과 출처만 다른 상세. 저장본과 서버 값을 구분할 때 쓴다.
    private static func detail(_ iso2: String, sources: [String]) -> CountryDetail {
        let sample = CountryDetail.sample(iso2: iso2)
        return CountryDetail(
            iso2: iso2,
            m49Region: sample.m49Region,
            m49Subregion: sample.m49Subregion,
            stats: sample.stats,
            content: sample.content,
            sources: sources,
            photo: sample.photo,
            map: sample.map,
            attribution: sample.attribution
        )
    }

    private static func country(_ iso2: String, on date: LocalDate) -> TodayCountry {
        TodayCountry(date: date, iso2: iso2, cycleNumber: 1, isOverride: false)
    }
}

// MARK: - 기도

extension TodayViewModelTests {
    @Test("기도하면 오늘 날짜로 저장되고 기도한 상태가 된다")
    func pray_loaded_recordsTodayAndMarksPrayed() async throws {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        try viewModel.pray()

        #expect(prayerRecords.records() == [PrayerRecord(iso2: "KR", date: today)])
        #expect(viewModel.isPrayed)
    }

    @Test("다시 눌러도 한 번만 저장된다")
    func pray_twice_recordsOnce() async throws {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        try viewModel.pray()
        try viewModel.pray()

        #expect(prayerRecords.records().count == 1)
    }

    @Test("다음 날 다시 읽으면 다시 기도할 수 있다")
    func load_nextDay_isNotPrayed() async throws {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        await todayRepository.setRefreshed(.success(Self.country("KR", on: tomorrow)), on: tomorrow)
        let viewModel = makeViewModel()
        await viewModel.load()
        try viewModel.pray()

        dates.setToday(tomorrow)
        await viewModel.load()

        #expect(!viewModel.isPrayed)
    }

    @Test("다른 화면에서 기도했으면 서버를 다시 부르지 않아도 기도한 상태가 된다")
    func load_prayedElsewhereWithinInterval_isPrayed() async throws {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        try prayerRecords.record(iso2: "KR", on: today)
        await viewModel.load()

        #expect(viewModel.isPrayed)
    }

    @Test("보이는 날짜가 지난 뒤 누르면 어제의 나라를 오늘 날짜로 남기지 않는다")
    func pray_shownDateIsPast_recordsNothing() async throws {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        let viewModel = makeViewModel()
        await viewModel.load()

        dates.setToday(tomorrow)
        try viewModel.pray()

        #expect(prayerRecords.records().isEmpty)
        #expect(!viewModel.isPrayed)
    }

    @Test("나라를 보이기 전에는 아무것도 남기지 않는다")
    func pray_notLoaded_recordsNothing() throws {
        let viewModel = makeViewModel()

        try viewModel.pray()

        #expect(prayerRecords.records().isEmpty)
        #expect(prayerRecords.recordCallCount == 0)
    }

    @Test("저장하지 못하면 에러를 내고 기도하지 않은 상태로 둔다")
    func pray_saveFails_throwsAndStaysNotPrayed() async {
        await givenServer("KR", detail: .sample(iso2: "KR"))
        prayerRecords.setRecordError(.saveFailed)
        let viewModel = makeViewModel()
        await viewModel.load()

        #expect(throws: PrayerRecordError.saveFailed) { try viewModel.pray() }
        #expect(!viewModel.isPrayed)
    }
}
