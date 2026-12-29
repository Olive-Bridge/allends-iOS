//
//  PrayedCountriesViewModel.swift
//  MyPrayer
//

import Domain
import Foundation
import Observation

/// 나라별 기도 화면의 상태. 기기 기도 기록으로 나라별 횟수와 비율, 아직 기도하지 않은 나라를 계산한다.
///
/// 국가 상세에서 기도하고 돌아올 수 있으므로 나타날 때, 앱이 다시 활성화될 때, 날짜가 바뀔 때(`load()`) 다시 계산한다.
@MainActor
@Observable
public final class PrayedCountriesViewModel {
    /// 아직 기도하지 않은 나라. 나라 목록이 있어야 알 수 있다.
    public enum RemainingState: Equatable, Sendable {
        case loading
        case loaded([ContinentProgress])
        case failed
    }

    public private(set) var summary: PrayerSummary
    /// 나라별 기도 횟수와 마지막 기도 날.
    public private(set) var countries: [PrayedCountry]
    public private(set) var remaining = RemainingState.loading

    @ObservationIgnored private let reader: PrayerRecordsReader
    /// 마지막으로 읽은 나라 목록.
    @ObservationIgnored private var countryList: [CountrySummary]?

    /// - Parameter calendar: 날짜를 시각으로 바꿀 달력. 앱은 기기 달력을 쓰고 테스트가 바꿔 넣는다.
    public init(
        prayerRecords: any PrayerRecordRepository,
        countryRepository: any CountryRepository,
        dateProvider: any CurrentDateProviding,
        calendar: Calendar = .current
    ) {
        reader = PrayerRecordsReader(
            prayerRecords: prayerRecords,
            countryRepository: countryRepository,
            dateProvider: dateProvider,
            calendar: calendar
        )
        let result = reader.initial()
        summary = result.summary
        countries = result.countries
    }

    /// 아직 기도하지 않은 나라 수. 나라 목록을 받기 전에는 요약으로 어림한다.
    var remainingCount: Int {
        if case let .loaded(continents) = remaining {
            return continents.reduce(0) { $0 + $1.remainingISO2s.count }
        }
        return max(0, summary.allCountryCount - summary.prayedCountryCount)
    }

    /// 기도 기록과 저장된 나라 목록으로 다시 계산한다. 저장된 목록이 없으면 서버에서 받는다.
    public func load() async {
        if let cached = await reader.cachedCountries() {
            countryList = cached
        }
        update()
        guard countryList == nil else { return }
        remaining = .loading
        do {
            countryList = try await reader.refreshCountries()
        } catch {
            // Repository 가 보고했다. 화면이 사라져 취소된 실패면 불러오는 중으로 두고, 다시 나타날 때 읽는다.
            guard !Task.isCancelled else { return }
        }
        update()
        // 겹쳐 불린 다른 읽기가 목록을 받았으면 `update()` 가 이미 반영했다.
        if countryList == nil {
            remaining = .failed
        }
    }

    private func update() {
        let result = reader.read(countries: countryList)
        summary = result.summary
        countries = result.countries
        if let continents = result.continents {
            remaining = .loaded(continents)
        }
    }
}
