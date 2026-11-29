//
//  PrayerRecordSnapshot.swift
//  Data
//

import Domain

/// `PrayerRecord` 의 저장 형식.
struct PrayerRecordSnapshot: Codable, Sendable, Hashable {
    let iso2: String
    let date: LocalDate

    init(_ record: PrayerRecord) {
        iso2 = record.iso2
        date = record.date
    }

    func toDomain() -> PrayerRecord {
        PrayerRecord(iso2: iso2, date: date)
    }
}
