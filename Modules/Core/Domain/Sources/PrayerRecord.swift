//
//  PrayerRecord.swift
//  Domain
//

/// 한 번의 기도 기록. 나라마다 하루에 한 번이라 (나라, 날짜) 쌍이 곧 기록 하나다.
public struct PrayerRecord: Sendable, Hashable {
    /// 대문자 ISO 3166-1 alpha-2.
    public let iso2: String
    /// 기도한 기기 현지 날짜.
    public let date: LocalDate

    public init(iso2: String, date: LocalDate) {
        self.iso2 = iso2
        self.date = date
    }
}
