//
//  TodayCountrySnapshot.swift
//  Data
//

import Domain

/// `TodayCountry` 의 저장 형식.
struct TodayCountrySnapshot: Codable, Sendable {
    let date: LocalDate
    let iso2: String
    let cycleNumber: Int?
    let isOverride: Bool

    init(_ country: TodayCountry) {
        date = country.date
        iso2 = country.iso2
        cycleNumber = country.cycleNumber
        isOverride = country.isOverride
    }

    func toDomain() -> TodayCountry {
        TodayCountry(date: date, iso2: iso2, cycleNumber: cycleNumber, isOverride: isOverride)
    }
}
