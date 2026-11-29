//
//  MyPrayerViewModel.swift
//  MyPrayer
//

import Domain
import Foundation
import Observation

/// 나의 기도 탭의 요약. 기기 기도 기록으로 계산한다.
///
/// 다른 탭에서 기도했을 수 있으므로 나타날 때, 앱이 다시 활성화될 때, 날짜가 바뀔 때(`load()`) 다시 계산한다.
/// 분모 규칙은 `PrayerRecordsReader` 에 있다.
@MainActor
@Observable
public final class MyPrayerViewModel {
    public private(set) var summary: PrayerSummary

    @ObservationIgnored private let reader: PrayerRecordsReader

    /// - Parameter calendar: 요약의 오늘을 시각으로 바꿀 달력. 앱은 기기 달력을 쓰고 테스트가 바꿔 넣는다.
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
        summary = reader.initial().summary
    }

    /// 기도 기록과 저장된 나라 목록 수로 요약을 다시 계산한다.
    public func load() async {
        summary = await reader.read().summary
    }
}
