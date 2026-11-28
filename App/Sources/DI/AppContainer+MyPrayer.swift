//
//  AppContainer+MyPrayer.swift
//  AllEnds
//

import Domain
import MyPrayer
import MyPrayerInterface
import Navigation
import SwiftUI

extension AppContainer {
    /// MyPrayer 탭의 루트 화면.
    ///
    /// 기기 기록 연결 전이라 샘플을 넘긴다(기능 단계에서 바꾼다).
    func makeMyPrayerView(router: any Routing) -> MyPrayerView {
        MyPrayerView(summary: .sample, router: router)
    }

    /// `MyPrayerRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: MyPrayerRoute, router: any Routing) -> some View {
        switch route {
        case .main:
            makeMyPrayerView(router: router)
        case .prayedCountries:
            PrayedCountriesView(summary: .sample, records: PrayedCountry.samples, router: router)
        }
    }
}
