//
//  AppContainer+Settings.swift
//  AllEnds
//

import Foundation
import Navigation
import Settings
import SettingsInterface
import SwiftUI

extension AppContainer {
    /// Settings 탭의 루트 화면.
    func makeSettingsView(router: any Routing) -> SettingsView {
        SettingsView(
            viewModel: SettingsViewModel(
                appVersion: Self.appVersion,
                configRepository: configRepository,
                preferences: preferences
            ),
            router: router
        )
    }

    /// `SettingsRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: SettingsRoute, router: any Routing) -> some View {
        switch route {
        case .main:
            makeSettingsView(router: router)
        case .language:
            LanguageSelectionView(viewModel: LanguageSelectionViewModel(preferences: preferences))
        }
    }

    /// 설치된 앱 버전(`CFBundleShortVersionString`). 읽지 못하면 빈 문자열.
    private static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: InfoKey.shortVersion) as? String ?? ""
    }
}

private enum InfoKey {
    static let shortVersion = "CFBundleShortVersionString"
}
