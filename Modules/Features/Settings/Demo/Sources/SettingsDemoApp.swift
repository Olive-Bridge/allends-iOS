//
//  SettingsDemoApp.swift
//  SettingsDemo
//
//  Settings 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  Settings 범위에서만 흉내 낸다.
//

import DesignSystem
import Navigation
import Settings
import SettingsInterface
import SwiftUI

@main
struct SettingsDemoApp: App {
    @State private var router = Router()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                SettingsView()
                    .navigationDestination(for: SettingsRoute.self) { route in
                        switch route {
                        case .main:
                            SettingsView()
                        }
                    }
            }
            .theme(.standard)
        }
    }
}
