//
//  SettingsView.swift
//  Settings
//

import DesignSystem
import SwiftUI

/// Settings 의 첫 화면. 스캐폴드가 만든 자리표시 화면이다.
public struct SettingsView: View {
    public init() {}

    public var body: some View {
        AppStatusView.empty(title: String(localized: "설정", bundle: .module))
    }
}
