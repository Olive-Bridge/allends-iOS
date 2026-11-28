//
//  PrayedCountry.swift
//  Domain
//

import Foundation

/// 기도한 나라 목록의 한 행.
public struct PrayedCountry: Sendable, Hashable {
    public let iso2: String
    public let count: Int
    public let lastPrayedAt: Date

    public init(iso2: String, count: Int, lastPrayedAt: Date) {
        self.iso2 = iso2
        self.count = count
        self.lastPrayedAt = lastPrayedAt
    }
}
