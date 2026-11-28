//
//  Components.Schemas.TodayResponse+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.TodayResponse {
    /// - Throws: 날짜가 `yyyy-MM-dd` 가 아니면 `.invalidData`.
    func toDomain() throws(TodayError) -> TodayCountry {
        guard let localDate = LocalDate(string: date) else {
            throw .invalidData
        }
        return TodayCountry(date: localDate, iso2: iso2, cycleNumber: cycleNo, isOverride: isOverride)
    }
}
