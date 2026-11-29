//
//  WorldViewModelTests.swift
//  WorldTests
//

import Domain
import DomainTesting
import Foundation
import os
import Testing
@testable import World

@MainActor
@Suite("WorldViewModel")
struct WorldViewModelTests {
    private let world = StubWorldRepository()
    private let countries = StubCountryRepository()
    private let clock = TestClock()
    private let pinnedCountries = InMemoryPinnedCountryRepository()

    @Test("저장된 세계 현황이 있으면 먼저 보이고 서버 값으로 바꾼다")
    func load_cachedStatsThenServer_showsServerStats() async {
        let fresh = Self.stats(christianPercent: 30)
        let world = StubWorldRepository(cached: Self.stats(christianPercent: 29), refreshed: .success(fresh))
        let viewModel = makeViewModel(world: world)

        await viewModel.load()

        #expect(viewModel.stats == .loaded(fresh))
    }

    @Test("서버를 기다리는 동안 저장된 세계 현황을 보인다")
    func load_whileWaitingForServer_showsCachedStats() async {
        let cached = Self.stats(christianPercent: 29)
        let world = StubWorldRepository(cached: cached, refreshed: .success(Self.stats(christianPercent: 30)))
        let viewModel = makeViewModel(world: world)
        let observed = OSAllocatedUnfairLock<WorldViewModel.StatsState?>(initialState: nil)
        await world.setOnRefresh {
            let state = await viewModel.stats
            observed.withLock { $0 = state }
        }

        await viewModel.load()

        #expect(observed.withLock { $0 } == .loaded(cached))
    }

    @Test("방금 받았으면 서버를 다시 부르지 않는다")
    func load_recentlyRefreshed_skipsServer() async {
        let world = StubWorldRepository(refreshed: .success(Self.stats(christianPercent: 30)))
        let viewModel = makeViewModel(world: world)
        await viewModel.load()

        clock.advance(by: 9 * 60)
        await viewModel.load()

        #expect(await world.refreshCount == 1)
    }

    @Test("간격이 지나면 서버를 다시 부른다")
    func load_afterInterval_refreshesAgain() async {
        let world = StubWorldRepository(refreshed: .success(Self.stats(christianPercent: 30)))
        let viewModel = makeViewModel(world: world)
        await viewModel.load()

        clock.advance(by: 10 * 60)
        await viewModel.load()

        #expect(await world.refreshCount == 2)
    }

    @Test("기기 시계를 되돌리면 받은 지 얼마 안 됐어도 서버를 다시 부른다")
    func load_clockMovedBack_refreshesAgain() async {
        let world = StubWorldRepository(refreshed: .success(Self.stats(christianPercent: 30)))
        let countries = StubCountryRepository(refreshedCountries: .success([Self.summary("KR")]))
        let viewModel = makeViewModel(world: world, countries: countries)
        await viewModel.load()

        clock.advance(by: -60)
        await viewModel.load()

        #expect(await world.refreshCount == 2)
        #expect(await countries.refreshCountriesCount == 2)
    }

    @Test("나라 목록을 방금 받았으면 서버를 다시 부르지 않는다")
    func load_countriesRecentlyRefreshed_skipsServer() async {
        let countries = StubCountryRepository(refreshedCountries: .success([Self.summary("KR")]))
        let viewModel = makeViewModel(countries: countries)
        await viewModel.load()

        clock.advance(by: 9 * 60)
        await viewModel.load()

        #expect(await countries.refreshCountriesCount == 1)
    }

    @Test("나라 목록 읽기가 겹치면 나중에 시작한 읽기의 결과만 남는다")
    func load_countriesOverlapping_keepsLatestResult() async {
        let older = [Self.summary("JP")]
        let newer = [Self.summary("KR")]
        let countries = StubCountryRepository(refreshedCountries: .success(older))
        let viewModel = makeViewModel(countries: countries)
        // 첫 읽기가 서버를 기다리는 동안 두 번째 읽기를 끝까지 돌린다. 첫 응답은 그 뒤에 온다.
        await countries.setOnRefreshCountries {
            await countries.setOnRefreshCountries {}
            await countries.setRefreshedCountries(.success(newer))
            await viewModel.load()
            await countries.setRefreshedCountries(.success(older))
        }

        await viewModel.load()

        #expect(viewModel.countries == .loaded(newer))
    }

    @Test("화면이 사라져 취소된 읽기가 실패하면 실패 화면으로 바꾸지 않는다")
    func load_cancelledFailure_staysLoading() async {
        let viewModel = makeViewModel()
        // 테스트는 메인 액터에서 돌아 이 작업은 아래 await 전까지 시작하지 않는다. 취소가 늘 먼저 걸린다.
        let load = Task { await viewModel.load() }
        load.cancel()

        await load.value

        #expect(viewModel.stats == .loading)
        #expect(viewModel.countries == .loading)
    }

    @Test("이전 읽기가 늦게 실패해도 새 읽기가 진행 중이면 실패로 덮지 않는다")
    func load_olderFailsWhileNewerPending_doesNotOverwriteWithFailure() async {
        let countries = StubCountryRepository()
        let viewModel = makeViewModel(countries: countries)
        let (started, startedContinuation) = AsyncStream<Void>.makeStream()
        let (gate, gateContinuation) = AsyncStream<Void>.makeStream()
        let newerLoad = OSAllocatedUnfairLock<Task<Void, Never>?>(initialState: nil)
        // 첫 요청이 답하기 전에 두 번째 읽기를 시작하고, 두 번째 요청은 문이 열릴 때까지 붙잡는다.
        await countries.setOnRefreshCountries {
            await countries.setOnRefreshCountries {
                startedContinuation.yield()
                for await _ in gate {
                    break
                }
            }
            newerLoad.withLock { $0 = Task { await viewModel.load() } }
            for await _ in started {
                break
            }
        }

        await viewModel.load()
        let whileNewerPending = viewModel.countries
        await countries.setRefreshedCountries(.success([Self.summary("KR")]))
        gateContinuation.yield()
        await newerLoad.withLock { $0 }?.value

        // 이전 실패가 덮지 않아 새 읽기가 끝날 때까지 불러오는 중이고, 끝나면 새 읽기의 결과가 보인다.
        #expect(whileNewerPending == .loading)
        #expect(viewModel.countries == .loaded([Self.summary("KR")]))
    }

    @Test("겹쳐 불리면 나중에 시작한 읽기의 결과만 남는다")
    func load_overlapping_keepsLatestResult() async {
        let older = Self.stats(christianPercent: 1)
        let newer = Self.stats(christianPercent: 2)
        let world = StubWorldRepository(refreshed: .success(older))
        let viewModel = makeViewModel(world: world)
        // 첫 읽기가 서버를 기다리는 동안 두 번째 읽기를 끝까지 돌린다. 첫 응답은 그 뒤에 온다.
        await world.setOnRefresh {
            await world.setOnRefresh {}
            await world.setRefreshed(.success(newer))
            await viewModel.load()
            await world.setRefreshed(.success(older))
        }

        await viewModel.load()

        #expect(viewModel.stats == .loaded(newer))
    }

    @Test("서버가 실패해도 저장된 세계 현황을 둔다")
    func load_statsFailWithCache_keepsCached() async {
        let cached = Self.stats(christianPercent: 29)
        let viewModel = makeViewModel(world: StubWorldRepository(cached: cached))

        await viewModel.load()

        #expect(viewModel.stats == .loaded(cached))
    }

    @Test("세계 현황 저장본도 서버도 없으면 실패다")
    func load_statsFailWithoutCache_fails() async {
        let viewModel = makeViewModel(world: world)

        await viewModel.load()

        #expect(viewModel.stats == .failed)
    }

    @Test("나라 목록 서버가 실패해도 저장본을 둔다")
    func load_countriesFailWithCache_keepsCached() async {
        let cached = [CountrySummary(iso2: "KR", m49Region: "Asia", m49Subregion: "Eastern Asia")]
        let viewModel = makeViewModel(countries: StubCountryRepository(cachedCountries: cached))

        await viewModel.load()

        #expect(viewModel.countries == .loaded(cached))
    }

    @Test("나라 목록 저장본도 서버도 없으면 실패이고 목록은 비어 있다")
    func load_countriesFailWithoutCache_fails() async {
        let viewModel = makeViewModel(world: world)

        await viewModel.load()

        #expect(viewModel.countries == .failed)
        #expect(viewModel.countryList.isEmpty)
    }

    @Test("실패한 뒤 다시 읽어 성공하면 보인다")
    func load_retryAfterFailure_loads() async {
        let viewModel = makeViewModel(world: world)
        await viewModel.load()
        let stats = Self.stats(christianPercent: 31)
        await world.setRefreshed(.success(stats))

        await viewModel.load()

        #expect(viewModel.stats == .loaded(stats))
    }

    // MARK: - 고정

    @Test("저장된 고정 나라를 처음부터 보인다")
    func init_storedPins_showsPinned() {
        pinnedCountries.setPinned(["MM", "KR"])

        #expect(makeViewModel().pinned == ["MM", "KR"])
    }

    @Test("고정하면 저장되고 맨 뒤에 붙는다")
    func pin_appendsAndSaves() {
        pinnedCountries.setPinned(["KR"])
        let viewModel = makeViewModel()

        viewModel.pin("JP")

        #expect(viewModel.pinned == ["KR", "JP"])
        #expect(pinnedCountries.pinnedISO2s() == ["KR", "JP"])
    }

    @Test("이미 고정한 나라를 다시 고정해도 한 번만 남는다")
    func pin_alreadyPinned_keepsOnce() {
        pinnedCountries.setPinned(["KR"])
        let viewModel = makeViewModel()

        viewModel.pin("KR")

        #expect(pinnedCountries.pinnedISO2s() == ["KR"])
    }

    @Test("고정을 풀면 저장소에서도 빠진다")
    func unpin_removesAndSaves() {
        pinnedCountries.setPinned(["KR", "JP"])
        let viewModel = makeViewModel()

        viewModel.unpin("KR")

        #expect(pinnedCountries.pinnedISO2s() == ["JP"])
    }

    @Test("순서를 바꾸면 그 순서로 저장된다")
    func movePinned_savesOrder() {
        pinnedCountries.setPinned(["KR", "JP", "MM"])
        let viewModel = makeViewModel()

        viewModel.movePinned(visible: ["KR", "JP", "MM"], from: IndexSet(integer: 2), to: 0)

        #expect(pinnedCountries.pinnedISO2s() == ["MM", "KR", "JP"])
    }

    @Test("다른 화면에서 바꾼 고정을 나타날 때 다시 읽는다")
    func load_pinsChangedElsewhere_rereads() async {
        let viewModel = makeViewModel()

        pinnedCountries.setPinned(["FR"])
        await viewModel.load()

        #expect(viewModel.pinned == ["FR"])
    }

    private func makeViewModel(
        world: StubWorldRepository? = nil,
        countries: StubCountryRepository? = nil
    ) -> WorldViewModel {
        WorldViewModel(
            worldRepository: world ?? self.world,
            countryRepository: countries ?? self.countries,
            pinnedCountries: pinnedCountries,
            now: { [clock] in clock.now }
        )
    }

    private static func summary(_ iso2: String) -> CountrySummary {
        CountrySummary(iso2: iso2, m49Region: "Asia", m49Subregion: "")
    }

    private static func stats(christianPercent: Decimal) -> WorldStats {
        let part = PartOfTotal(part: 1, total: 2, percent: 50)
        return WorldStats(
            unreachedPopulation: part,
            unreachedGroups: part,
            languagesWithoutResources: part,
            christianPercent: christianPercent,
            fetchedAt: Date(timeIntervalSince1970: 0)
        )
    }
}
