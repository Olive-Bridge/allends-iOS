//
//  MyPrayerRoute.swift
//  MyPrayerInterface
//

import Navigation

/// MyPrayer 가 제공하는 화면들.
///
/// MyPrayer 의 화면으로 가려면 이 값을 `Routing.push` 한다. 값을 실제 화면으로 바꾸는 것은 App 이다.
public enum MyPrayerRoute: Route {
    /// 나의 기도 탭 첫 화면.
    case main
    /// 기도한 나라 목록('자세히').
    case prayedCountries
    /// 월별 기도 기록('월별 보기').
    case monthlyPrayers
}
