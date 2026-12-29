//
//  PrayerRecordsReader.swift
//  MyPrayer
//

import Domain
import Foundation

/// 나의 기도 두 화면이 함께 쓰는 계산. 기기 기도 기록과 저장된 나라 목록 수로 요약과 나라별 기록을 만든다.
///
/// 기도한 나라 비율의 분모는 저장된 나라 목록의 수이고, 목록이 없거나 비어 있으면 `CountryCatalog.totalCount` 다
/// (분모가 0 이 되지 않게).
struct PrayerRecordsReader {
    /// 계산 결과.
    struct Output {
        let summary: PrayerSummary
        let countries: [PrayedCountry]
        /// 대륙별 진행도. 나라 목록이 없으면 `nil`.
        let continents: [ContinentProgress]?
    }

    let prayerRecords: any PrayerRecordRepository
    let countryRepository: any CountryRepository
    let dateProvider: any CurrentDateProviding
    /// 날짜를 시각으로 바꿀 달력. 앱은 기기 달력을 쓰고 테스트가 바꿔 넣는다.
    let calendar: Calendar

    /// 나라 목록 수를 기다리지 않는 첫 계산. 분모는 `CountryCatalog.totalCount` 다(빈 화면을 피하려고).
    func initial() -> Output {
        read(countries: nil)
    }

    /// 저장된 나라 목록 수를 읽어 다시 계산한다.
    func read() async -> Output {
        await read(countries: cachedCountries())
    }

    /// 저장된 나라 목록. 없거나 비어 있으면 `nil`.
    func cachedCountries() async -> [CountrySummary]? {
        guard let countries = await countryRepository.cachedCountries(), !countries.isEmpty else { return nil }
        return countries
    }

    /// 서버에서 받은 나라 목록. 비어 있으면 `nil`.
    func refreshCountries() async throws(CountryError) -> [CountrySummary]? {
        let countries = try await countryRepository.refreshCountries()
        return countries.isEmpty ? nil : countries
    }

    /// 주어진 나라 목록과 지금의 기도 기록으로 계산한다.
    func read(countries: [CountrySummary]?) -> Output {
        let records = prayerRecords.records()
        return Output(
            summary: PrayerStatistics.summary(
                records: records,
                today: dateProvider.today(),
                allCountryCount: countries?.count ?? CountryCatalog.totalCount,
                calendar: calendar
            ),
            countries: PrayerStatistics.prayedCountries(records: records, calendar: calendar),
            continents: countries.map { PrayerStatistics.continentProgress(records: records, countries: $0) }
        )
    }
}
