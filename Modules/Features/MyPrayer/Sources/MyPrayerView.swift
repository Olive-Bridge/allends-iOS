//
//  MyPrayerView.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// MyPrayer 의 첫 화면. 스캐폴드가 만든 자리표시 화면이다.
public struct MyPrayerView: View {
    public init() {}

    public var body: some View {
        AppStatusView.empty(title: String(localized: "나의 기도", bundle: .module))
    }
}
