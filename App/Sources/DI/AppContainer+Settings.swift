//
//  AppContainer+Settings.swift
//  AllEnds
//

import Settings
import SettingsInterface
import SwiftUI

extension AppContainer {
    /// Settings 탭의 루트 화면.
    func makeSettingsView() -> SettingsView {
        SettingsView()
    }

    /// `SettingsRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: SettingsRoute) -> some View {
        switch route {
        case .main:
            SettingsView()
        }
    }
}
