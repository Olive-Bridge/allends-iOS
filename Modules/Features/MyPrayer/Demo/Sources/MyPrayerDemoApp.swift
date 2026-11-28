//
//  MyPrayerDemoApp.swift
//  MyPrayerDemo
//
//  MyPrayer 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  MyPrayer 범위에서만 흉내 낸다.
//

import DesignSystem
import MyPrayer
import MyPrayerInterface
import Navigation
import SwiftUI

@main
struct MyPrayerDemoApp: App {
    @State private var router = Router()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                MyPrayerView()
                    .navigationDestination(for: MyPrayerRoute.self) { route in
                        switch route {
                        case .main:
                            MyPrayerView()
                        }
                    }
            }
            .theme(.standard)
        }
    }
}
