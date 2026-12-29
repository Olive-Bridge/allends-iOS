//
//  CountryDetailViewModel.swift
//  World
//

import Domain
import Observation

/// 국가 상세의 상태. 저장본을 먼저 보이고 서버에서 다시 받는다.
///
/// 앱 언어가 바뀌어 다시 읽으면 이전 언어의 상세는 저장본이 없는 것과 같다(불러오는 중부터 다시).
///
/// 기도 여부(기기 현지 오늘 날짜)와 고정 여부는 기기 기록에서 읽는다. 다른 화면에서 바꿨을 수 있으므로
/// `load()` 마다 다시 읽는다. 앱이 다시 활성화되거나 날짜가 바뀌면 화면이 `refreshDeviceState()` 로
/// 서버를 부르지 않고 이것만 다시 읽는다. 고정은 세계 탭과 같은 저장소를 쓴다.
@MainActor
@Observable
public final class CountryDetailViewModel {
    public enum State: Equatable, Sendable {
        case loading
        case loaded(CountryDetail)
        /// 서버에 없는 나라(잘못된 주소). 다시 시도해도 같으므로 연결 실패와 구분한다.
        case notFound
        case failed
    }

    public let iso2: String
    public private(set) var state = State.loading
    /// 이 나라를 오늘 기도했는지.
    public private(set) var isPrayed = false
    /// 이 나라를 세계 탭 위에 고정했는지.
    public private(set) var isPinned = false

    @ObservationIgnored private let countryRepository: any CountryRepository
    @ObservationIgnored private let prayerRecords: any PrayerRecordRepository
    @ObservationIgnored private let pinnedCountries: any PinnedCountryRepository
    @ObservationIgnored private let dateProvider: any CurrentDateProviding
    @ObservationIgnored private let preferences: any AppPreferencesControlling
    /// 보이는 상세를 읽은 언어.
    @ObservationIgnored private var loadedLanguage: AppLanguage?
    /// 마지막으로 시작한 읽기. 겹쳐 불리면 나중 것의 결과만 쓴다.
    @ObservationIgnored private var generation = 0

    public init(
        iso2: String,
        countryRepository: any CountryRepository,
        prayerRecords: any PrayerRecordRepository,
        pinnedCountries: any PinnedCountryRepository,
        dateProvider: any CurrentDateProviding,
        preferences: any AppPreferencesControlling
    ) {
        self.iso2 = iso2
        self.countryRepository = countryRepository
        self.prayerRecords = prayerRecords
        self.pinnedCountries = pinnedCountries
        self.dateProvider = dateProvider
        self.preferences = preferences
        refreshDeviceState()
    }

    /// 이 나라를 오늘 기도했다고 남긴다. 이미 기도했으면 다시 남기지 않는다.
    ///
    /// - Throws: 기기에 남기지 못했다. 화면은 알림을 띄우고 버튼을 그대로 둔다(Repository 가 보고했다).
    public func pray() throws(PrayerRecordError) {
        try prayerRecords.record(iso2: iso2, on: dateProvider.today())
        refreshDeviceState()
    }

    /// 고정했으면 풀고, 아니면 고정 목록 맨 뒤에 더한다(세계 탭의 고정과 같다).
    public func togglePin() {
        var pinned = pinnedCountries.pinnedISO2s()
        if pinned.contains(iso2) {
            pinned.removeAll { $0 == iso2 }
        } else {
            pinned.append(iso2)
        }
        pinnedCountries.setPinned(pinned)
        refreshDeviceState()
    }

    public func load() async {
        refreshDeviceState()
        generation += 1
        let current = generation
        let language = preferences.language
        if loadedLanguage != language {
            state = .loading
            loadedLanguage = nil
        }

        if loadedLanguage == nil {
            let cached = await countryRepository.cachedDetail(iso2: iso2, language: language)
            if let cached, current == generation {
                show(cached, language: language)
            }
        }

        do {
            let detail = try await countryRepository.refreshDetail(iso2: iso2, language: language)
            guard current == generation else { return }
            show(detail, language: language)
        } catch {
            // Repository 가 보고했다. 저장본이 있으면 그대로 둔다.
            // 화면이 사라져 `.task` 가 취소된 실패면 불러오는 중으로 둔다. 다시 나타날 때 처음부터 읽는다.
            guard current == generation, loadedLanguage == nil, !Task.isCancelled else { return }
            state = error == .notFound ? .notFound : .failed
        }
    }

    /// 기도·고정 여부만 기기 기록에서 다시 읽는다. 서버는 부르지 않는다.
    public func refreshDeviceState() {
        isPrayed = prayerRecords.hasPrayed(iso2: iso2, on: dateProvider.today())
        isPinned = pinnedCountries.pinnedISO2s().contains(iso2)
    }

    private func show(_ detail: CountryDetail, language: AppLanguage) {
        state = .loaded(detail)
        loadedLanguage = language
    }
}
