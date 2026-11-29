//
//  WorldViewModel.swift
//  World
//

import Domain
import Foundation
import Observation

/// 세계 탭의 상태. 세계 현황과 나라 목록을 저장본으로 먼저 보이고 서버에서 다시 받는다.
///
/// 둘은 따로 받는다. 한쪽이 실패해도 다른 쪽은 보인다. 저장본이 있으면 서버가 실패해도 그대로 둔다.
/// 서버에서 받은 지 `Refresh.minimumInterval` 이 지나지 않은 쪽은 다시 부르지 않는다
/// (상세에서 뒤로 올 때마다 `.task` 가 다시 돈다). 겹쳐 불리면 나중에 시작한 읽기의 결과만 쓴다.
///
/// 고정한 나라는 기기 저장소에서 읽는다. 국가 상세에서 바꿨을 수 있으므로 `load()` 마다 다시 읽는다.
@MainActor
@Observable
public final class WorldViewModel {
    public enum StatsState: Equatable, Sendable {
        case loading
        case loaded(WorldStats)
        case failed
    }

    public enum CountriesState: Equatable, Sendable {
        case loading
        case loaded([CountrySummary])
        case failed
    }

    public private(set) var stats = StatsState.loading
    public private(set) var countries = CountriesState.loading
    /// 고정한 나라. 앞이 위다.
    public private(set) var pinned: [String]

    @ObservationIgnored private let worldRepository: any WorldRepository
    @ObservationIgnored private let countryRepository: any CountryRepository
    @ObservationIgnored private let pinnedCountries: any PinnedCountryRepository
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var statsGeneration = 0
    @ObservationIgnored private var countriesGeneration = 0
    /// 서버에서 마지막으로 받은 시각.
    @ObservationIgnored private var statsRefreshedAt: Date?
    @ObservationIgnored private var countriesRefreshedAt: Date?

    /// - Parameter now: 지금 시각. 서버를 다시 부를 간격을 잰다. 테스트가 바꿔 넣는다.
    public init(
        worldRepository: any WorldRepository,
        countryRepository: any CountryRepository,
        pinnedCountries: any PinnedCountryRepository,
        now: @escaping () -> Date = Date.init
    ) {
        self.worldRepository = worldRepository
        self.countryRepository = countryRepository
        self.pinnedCountries = pinnedCountries
        self.now = now
        pinned = pinnedCountries.pinnedISO2s()
    }

    /// 보이는 나라 목록. 아직 없으면 비어 있다.
    public var countryList: [CountrySummary] {
        if case let .loaded(list) = countries {
            return list
        }
        return []
    }

    /// 저장본 → 서버 순으로 세계 현황과 나라 목록을 읽는다.
    public func load() async {
        pinned = pinnedCountries.pinnedISO2s()
        async let stats: Void = loadStats()
        async let countries: Void = loadCountries()
        _ = await (stats, countries)
    }

    // MARK: - 고정

    /// 고정 목록 맨 뒤에 더한다. 이미 고정했으면 그대로 둔다.
    public func pin(_ iso2: String) {
        guard !pinned.contains(iso2) else { return }
        savePinned(pinned + [iso2])
    }

    public func unpin(_ iso2: String) {
        savePinned(pinned.filter { $0 != iso2 })
    }

    /// 보이는 고정 목록 안에서 옮긴다. 보이지 않는 고정 나라는 순서를 유지한 채 뒤로 간다(`PinnedOrder`).
    public func movePinned(visible: [String], from source: IndexSet, to destination: Int) {
        savePinned(PinnedOrder.reorder(pinned: pinned, visible: visible, from: source, to: destination))
    }

    private func savePinned(_ iso2s: [String]) {
        pinnedCountries.setPinned(iso2s)
        pinned = pinnedCountries.pinnedISO2s()
    }

    // MARK: - 읽기

    private func loadStats() async {
        guard !isFresh(statsRefreshedAt) else { return }
        statsGeneration += 1
        let current = statsGeneration
        if case .failed = stats {
            stats = .loading
        }
        if case .loading = stats {
            let cached = await worldRepository.cachedStats()
            if let cached, current == statsGeneration {
                stats = .loaded(cached)
            }
        }
        do {
            let fresh = try await worldRepository.refreshStats()
            guard current == statsGeneration else { return }
            stats = .loaded(fresh)
            statsRefreshedAt = now()
        } catch {
            // Repository 가 보고했다. 저장본이 있으면 그대로 둔다.
            // 화면이 사라져 `.task` 가 취소된 실패면 불러오는 중으로 둔다. 다시 나타날 때 처음부터 읽는다.
            guard current == statsGeneration, case .loading = stats, !Task.isCancelled else { return }
            stats = .failed
        }
    }

    private func loadCountries() async {
        guard !isFresh(countriesRefreshedAt) else { return }
        countriesGeneration += 1
        let current = countriesGeneration
        if case .failed = countries {
            countries = .loading
        }
        if case .loading = countries {
            let cached = await countryRepository.cachedCountries()
            if let cached, current == countriesGeneration {
                countries = .loaded(cached)
            }
        }
        do {
            let fresh = try await countryRepository.refreshCountries()
            guard current == countriesGeneration else { return }
            countries = .loaded(fresh)
            countriesRefreshedAt = now()
        } catch {
            // Repository 가 보고했다. 저장본이 있으면 그대로 둔다.
            // 화면이 사라져 `.task` 가 취소된 실패면 불러오는 중으로 둔다. 다시 나타날 때 처음부터 읽는다.
            guard current == countriesGeneration, case .loading = countries, !Task.isCancelled else { return }
            countries = .failed
        }
    }

    private func isFresh(_ refreshedAt: Date?) -> Bool {
        guard let refreshedAt else { return false }
        // 기기 시계를 되돌려 지난 시간이 음수면 오래된 것으로 본다.
        return (0 ..< Refresh.minimumInterval).contains(now().timeIntervalSince(refreshedAt))
    }
}

private enum Refresh {
    /// 서버에서 다시 받기까지의 최소 간격. 세계 현황과 나라 목록은 하루에 한 번 남짓 바뀐다.
    /// 10분.
    static let minimumInterval: TimeInterval = 600
}
