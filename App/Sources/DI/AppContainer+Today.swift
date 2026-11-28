//
//  AppContainer+Today.swift
//  AllEnds
//

import SwiftUI
import Today
import TodayInterface

extension AppContainer {
    /// Today 탭의 루트 화면.
    func makeTodayView() -> TodayView {
        TodayView()
    }

    /// `TodayRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: TodayRoute) -> some View {
        switch route {
        case .main:
            TodayView()
        }
    }
}
