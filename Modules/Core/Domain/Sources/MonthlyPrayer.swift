//
//  MonthlyPrayer.swift
//  Domain
//

import Foundation

/// 한 달 동안 기도한 날 수.
public struct MonthlyPrayer: Sendable, Hashable {
    /// 그 달의 1일. 연·월 표시에 쓴다.
    public let month: Date
    /// 한 나라 이상 기도한 날 수.
    public let prayedDays: Int
    /// 그 달의 전체 날 수(28~31). 이번 달도 지난 날이 아니라 전체 날 수다.
    public let dayCount: Int

    public init(month: Date, prayedDays: Int, dayCount: Int) {
        self.month = month
        self.prayedDays = prayedDays
        self.dayCount = dayCount
    }

    /// 그 달에 기도한 날의 비율(0...1).
    public var fraction: Double {
        dayCount > 0 ? Double(prayedDays) / Double(dayCount) : 0
    }
}
