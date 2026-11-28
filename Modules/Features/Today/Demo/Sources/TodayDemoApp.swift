//
//  TodayDemoApp.swift
//  TodayDemo
//
//  Today 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  Today 범위에서만 흉내 낸다.
//

import DesignSystem
import Domain
import Navigation
import SwiftUI
import Today
import TodayInterface

@main
struct TodayDemoApp: App {
    @State private var router = Router()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                TodayView(detail: .sample, router: router)
                    .navigationDestination(for: TodayRoute.self) { route in
                        switch route {
                        case .main:
                            TodayView(detail: .sample, router: router)
                        }
                    }
            }
            .theme(.standard)
        }
    }
}
