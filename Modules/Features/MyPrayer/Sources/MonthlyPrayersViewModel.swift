//
//  MonthlyPrayersViewModel.swift
//  MyPrayer
//

import Domain
import Foundation
import Observation

/// 월별 기도 기록 화면의 상태. 기기 기도 기록으로 달마다 기도한 날 수를 계산한다.
@MainActor
@Observable
public final class MonthlyPrayersViewModel {
    /// 최근 달이 먼저다. 이번 달은 늘 있다.
    public private(set) var months: [MonthlyPrayer] = []

    @ObservationIgnored private let prayerRecords: any PrayerRecordRepository
    @ObservationIgnored private let dateProvider: any CurrentDateProviding
    @ObservationIgnored private let calendar: Calendar

    /// - Parameter calendar: 달을 시각으로 바꿀 달력. 앱은 기기 달력을 쓰고 테스트가 바꿔 넣는다.
    public init(
        prayerRecords: any PrayerRecordRepository,
        dateProvider: any CurrentDateProviding,
        calendar: Calendar = .current
    ) {
        self.prayerRecords = prayerRecords
        self.dateProvider = dateProvider
        self.calendar = calendar
        load()
    }

    /// 지금의 기도 기록으로 다시 계산한다.
    public func load() {
        months = PrayerStatistics.monthlyPrayers(
            records: prayerRecords.records(),
            today: dateProvider.today(),
            calendar: calendar
        )
    }
}
