//
//  PrayedCountry+Sample.swift
//  Domain
//

/// 기기 기록의 대역이다. 기능 단계에서 지운다.
public extension PrayedCountry {
    /// 디자인 시안 `PrayerRecords` 대지의 8개국(2026년 11월).
    static let samples: [PrayedCountry] = sampleRows.map {
        PrayedCountry(iso2: $0.iso2, count: $0.count, lastPrayedAt: SampleDate.make(year: 2026, month: 11, day: $0.day))
    }

    private static let sampleRows: [(iso2: String, count: Int, day: Int)] = [
        ("KR", 6, 27), ("MM", 5, 26), ("NE", 2, 25), ("FR", 1, 24),
        ("MN", 3, 20), ("NP", 2, 18), ("SO", 1, 15), ("BR", 1, 10),
    ]
}
