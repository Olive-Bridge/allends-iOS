//
//  PrayerSummary.swift
//  Domain
//

import Foundation

/// 나의 기도 탭의 요약 수치.
public struct PrayerSummary: Sendable, Hashable {
    /// 하루도 빠짐없이 기도한 날 수.
    public let streakDays: Int
    /// 최근 7일의 상태. 마지막 칸이 오늘이다.
    public let recentDays: [PrayerDayStatus]
    /// `recentDays` 의 마지막 칸 날짜. 요일 표시에 쓴다.
    public let today: Date
    public let totalDays: Int
    public let totalCount: Int
    public let prayedCountryCount: Int
    public let allCountryCount: Int

    public init(
        streakDays: Int,
        recentDays: [PrayerDayStatus],
        today: Date,
        totalDays: Int,
        totalCount: Int,
        prayedCountryCount: Int,
        allCountryCount: Int
    ) {
        self.streakDays = streakDays
        self.recentDays = recentDays
        self.today = today
        self.totalDays = totalDays
        self.totalCount = totalCount
        self.prayedCountryCount = prayedCountryCount
        self.allCountryCount = allCountryCount
    }

    /// 기도한 나라 비율(0~1). 전체가 0 이면 0.
    public var prayedCountryFraction: Double {
        guard allCountryCount > 0 else { return 0 }
        return Double(prayedCountryCount) / Double(allCountryCount)
    }
}
