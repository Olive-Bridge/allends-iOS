//
//  ObservedPrayerRecordRepository.swift
//  AllEnds
//

import Domain

/// 기도를 새로 남긴 뒤 `didRecord` 를 부르는 `PrayerRecordRepository` 데코레이터.
///
/// 피처는 기도 기록만 알고, 기도한 뒤에 할 일(그날 남은 기도 알림 지우기)은 App 이 여기에 건다.
/// 저장에 실패하면 부르지 않는다. 이미 있던 기록이어도 부른다(다시 예약해도 결과가 같다).
struct ObservedPrayerRecordRepository: PrayerRecordRepository {
    private let base: any PrayerRecordRepository
    private let didRecord: @Sendable (PrayerRecord) -> Void

    init(base: any PrayerRecordRepository, didRecord: @escaping @Sendable (PrayerRecord) -> Void) {
        self.base = base
        self.didRecord = didRecord
    }

    func records() -> [PrayerRecord] {
        base.records()
    }

    func hasPrayed(iso2: String, on date: LocalDate) -> Bool {
        base.hasPrayed(iso2: iso2, on: date)
    }

    func record(iso2: String, on date: LocalDate) throws(PrayerRecordError) {
        try base.record(iso2: iso2, on: date)
        didRecord(PrayerRecord(iso2: iso2, date: date))
    }
}
