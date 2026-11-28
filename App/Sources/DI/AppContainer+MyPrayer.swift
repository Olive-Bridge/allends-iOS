//
//  AppContainer+MyPrayer.swift
//  AllEnds
//

import MyPrayer
import MyPrayerInterface
import SwiftUI

extension AppContainer {
    /// MyPrayer 탭의 루트 화면.
    func makeMyPrayerView() -> MyPrayerView {
        MyPrayerView()
    }

    /// `MyPrayerRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: MyPrayerRoute) -> some View {
        switch route {
        case .main:
            MyPrayerView()
        }
    }
}
