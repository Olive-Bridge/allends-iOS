//
//  PrayerDayStatus.swift
//  Domain
//

/// 연속 기록 카드의 하루 상태.
public enum PrayerDayStatus: Sendable, Hashable {
    /// 기도한 날.
    case prayed
    /// 기도하지 않은 날. 오늘이면 아직 기도하지 않은 것이다.
    case notPrayed
    /// 첫 기록보다 앞선 날(앱을 쓰기 전). 빠진 날로 치지 않는다.
    case beforeStart
}
