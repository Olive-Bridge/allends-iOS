//
//  PrayedCountriesViewModel.swift
//  MyPrayer
//

import Domain
import Foundation
import Observation

/// 기도한 나라 목록 화면의 상태. 기기 기도 기록으로 나라별 횟수와 비율을 계산한다.
///
/// 국가 상세에서 기도하고 돌아올 수 있으므로 나타날 때, 앱이 다시 활성화될 때, 날짜가 바뀔 때(`load()`) 다시 계산한다.
@MainActor
@Observable
public final class PrayedCountriesViewModel {
    public private(set) var summary: PrayerSummary
    /// 나라별 기도 횟수와 마지막 기도 날.
    public private(set) var countries: [PrayedCountry]

    @ObservationIgnored private let reader: PrayerRecordsReader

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

    /// 기도 기록과 저장된 나라 목록 수로 다시 계산한다.
    public func load() async {
        let result = await reader.read()
        summary = result.summary
        countries = result.countries
    }
}
