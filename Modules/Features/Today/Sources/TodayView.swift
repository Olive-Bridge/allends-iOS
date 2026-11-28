//
//  TodayView.swift
//  Today
//

import DesignSystem
import SwiftUI

/// Today 의 첫 화면. 스캐폴드가 만든 자리표시 화면이다.
public struct TodayView: View {
    public init() {}

    public var body: some View {
        AppStatusView.empty(title: String(localized: "오늘", bundle: .module))
    }
}
