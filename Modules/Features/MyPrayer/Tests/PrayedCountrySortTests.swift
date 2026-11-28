//
//  PrayedCountrySortTests.swift
//  MyPrayerTests
//

import Domain
import Foundation
@testable import MyPrayer
import Testing

@Suite("PrayedCountrySort")
struct PrayedCountrySortTests {
    @Test("최신순은 마지막 기도가 최근인 나라가 먼저다")
    func sorted_최신순_최근기도먼저() {
        let sorted = PrayedCountrySort.recent.sorted(PrayedCountry.samples)

        #expect(sorted.map(\.iso2) == ["KR", "MM", "NE", "FR", "MN", "NP", "SO", "BR"])
    }

    @Test("횟수가 같으면 최근에 기도한 나라가 먼저다")
    func sorted_횟수같음_최근기도먼저() {
        let sorted = PrayedCountrySort.count.sorted(PrayedCountry.samples)

        // NE(2번, 25일)와 NP(2번, 18일), FR(24일)·SO(15일)·BR(10일)은 1번
        #expect(sorted.map(\.iso2) == ["KR", "MM", "MN", "NE", "NP", "FR", "SO", "BR"])
    }
}
