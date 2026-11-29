//
//  TodayViewModel.swift
//  Today
//

import Domain
import Foundation
import Observation

/// 오늘 탭의 상태. 저장해 둔 오늘의 나라를 먼저 보이고, 서버에 다시 물어 다르면 바꾼다.
///
/// 저장본이 있으면 서버가 실패해도 그대로 둔다. 저장본도 없을 때만 실패 화면이다.
/// 날짜는 부를 때마다 다시 읽는다. 자정이 지나 다시 읽으면 이전 날의 나라는 지우고 처음부터 읽는다.
///
/// 같은 날짜·언어를 서버에서 받은 지 `Refresh.minimumInterval` 이 지나지 않았으면 다시 부르지 않는다.
/// 탭을 오가거나 알림 센터를 내렸다 올릴 때마다 서버를 부르지 않기 위해서다. 날짜·언어가 바뀌면 바로 부른다.
///
/// 기도 여부는 보이는 나라와 보이는 날짜(`.loaded` 의 `date`)로 정한다. 다른 화면(국가 상세)에서 기도했을 수 있으므로
/// 서버를 부르지 않는 경우에도 `load()` 마다 기기 기록을 다시 읽는다.
@MainActor
@Observable
public final class TodayViewModel {
    public enum State: Equatable, Sendable {
        case loading
        case loaded(CountryDetail, date: LocalDate)
        case failed
    }

    public private(set) var state = State.loading
    /// 보이는 나라를 보이는 날짜(`.loaded` 의 `date`)에 기도했는지.
    public private(set) var isPrayed = false

    @ObservationIgnored private let todayRepository: any TodayRepository
    @ObservationIgnored private let countryRepository: any CountryRepository
    @ObservationIgnored private let prayerRecords: any PrayerRecordRepository
    @ObservationIgnored private let dateProvider: any CurrentDateProviding
    @ObservationIgnored private let preferences: any AppPreferencesControlling
    /// 마지막으로 시작한 읽기. 겹쳐 불리면(나타날 때·활성화·자정) 나중 것의 결과만 쓴다.
    @ObservationIgnored private var generation = 0
    /// 보이는 상세를 읽은 언어. 언어가 바뀌었으면 이전 언어의 상세는 저장본이 없는 것과 같다.
    @ObservationIgnored private var loadedLanguage: AppLanguage?
    /// 서버에서 마지막으로 받은 날짜·언어와 그 시각.
    @ObservationIgnored private var lastServerRefresh: (date: LocalDate, language: AppLanguage, at: Date)?
    @ObservationIgnored private let now: () -> Date

    /// - Parameter now: 지금 시각. 서버를 다시 부를 간격을 잰다. 테스트가 바꿔 넣는다.
    public init(
        todayRepository: any TodayRepository,
        countryRepository: any CountryRepository,
        prayerRecords: any PrayerRecordRepository,
        dateProvider: any CurrentDateProviding,
        preferences: any AppPreferencesControlling,
        now: @escaping () -> Date = Date.init
    ) {
        self.todayRepository = todayRepository
        self.countryRepository = countryRepository
        self.prayerRecords = prayerRecords
        self.dateProvider = dateProvider
        self.preferences = preferences
        self.now = now
    }

    /// 저장본 → 서버 순으로 오늘의 나라를 읽는다. 방금 받은 날짜·언어면 아무것도 하지 않는다.
    public func load() async {
        let date = dateProvider.today()
        let language = preferences.language
        updatePrayed()
        guard !isFresh(date: date, language: language) else { return }
        generation += 1
        let current = generation
        if loadedDate != date || loadedLanguage != language {
            state = .loading
        }

        if let detail = await cachedDetail(on: date, language: language), current == generation {
            show(detail, on: date, language: language)
        }

        let refreshed = await refreshedDetail(on: date, language: language)
        guard current == generation else { return }
        if let refreshed {
            show(refreshed.detail, on: date, language: language)
            if refreshed.isFromServer {
                lastServerRefresh = (date, language, now())
            }
        } else if loadedDate != date || loadedLanguage != language {
            // 화면이 사라져 `.task` 가 취소된 실패면 불러오는 중으로 둔다. 다시 나타날 때 처음부터 읽는다.
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }

    /// 보이는 나라를 보이는 날짜로 기도했다고 남긴다. 이미 기도했으면 다시 남기지 않는다.
    ///
    /// 보이는 날짜가 오늘이 아니면(자정이 지나고 새 날짜를 아직 읽지 못한 틈) 남기지 않는다.
    /// 어제의 나라가 오늘 날짜로 남지 않게 해 캡슐 날짜와 기록을 늘 같게 한다. 곧 날짜 변경 알림으로 다시 읽는다.
    ///
    /// - Throws: 기기에 남기지 못했다. 화면은 알림을 띄우고 버튼을 그대로 둔다(Repository 가 보고했다).
    public func pray() throws(PrayerRecordError) {
        guard case let .loaded(detail, date) = state, date == dateProvider.today() else { return }
        try prayerRecords.record(iso2: detail.iso2, on: date)
        updatePrayed()
    }

    // MARK: - 읽기

    /// 보이는 나라를 보이는 날짜에 기도했는지 다시 읽는다.
    private func updatePrayed() {
        guard case let .loaded(detail, date) = state else {
            isPrayed = false
            return
        }
        isPrayed = prayerRecords.hasPrayed(iso2: detail.iso2, on: date)
    }

    /// 보이는 나라가 이 날짜·언어로 서버에서 받은 지 얼마 안 됐는지.
    private func isFresh(date: LocalDate, language: AppLanguage) -> Bool {
        guard
            let last = lastServerRefresh,
            last.date == date,
            last.language == language,
            loadedDate == date,
            loadedLanguage == language
        else {
            return false
        }
        // 기기 시계를 되돌려 지난 시간이 음수면 오래된 것으로 본다.
        return (0 ..< Refresh.minimumInterval).contains(now().timeIntervalSince(last.at))
    }

    private var loadedDate: LocalDate? {
        if case let .loaded(_, date) = state {
            return date
        }
        return nil
    }

    private func show(_ detail: CountryDetail, on date: LocalDate, language: AppLanguage) {
        state = .loaded(detail, date: date)
        loadedLanguage = language
        updatePrayed()
    }

    private func cachedDetail(on date: LocalDate, language: AppLanguage) async -> CountryDetail? {
        guard let today = await todayRepository.cachedCountry(on: date) else {
            return nil
        }
        return await countryRepository.cachedDetail(iso2: today.iso2, language: language)
    }

    /// 서버의 오늘 나라와 그 상세. 상세만 실패하면 그 나라의 저장본으로 대신한다(`isFromServer == false`).
    /// 둘 다 없으면 `nil`.
    private func refreshedDetail(
        on date: LocalDate,
        language: AppLanguage
    ) async -> (detail: CountryDetail, isFromServer: Bool)? {
        let today: TodayCountry
        do {
            today = try await todayRepository.refreshCountry(on: date)
        } catch {
            // Repository 가 보고했다. 화면은 저장본으로 남거나 실패 화면이 된다.
            return nil
        }
        do {
            return try await (countryRepository.refreshDetail(iso2: today.iso2, language: language), true)
        } catch {
            // Repository 가 보고했다. 서버가 고른 나라의 저장본이 있으면 그것을 쓴다(나라가 바뀐 경우).
            return await countryRepository.cachedDetail(iso2: today.iso2, language: language).map { ($0, false) }
        }
    }
}

private enum Refresh {
    /// 같은 날짜·언어를 서버에서 다시 받기까지의 최소 간격. 오늘의 나라는 날짜가 바뀔 때만 바뀌므로 넉넉히 둔다.
    /// 10분.
    static let minimumInterval: TimeInterval = 600
}
