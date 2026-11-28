//
//  AppContainer+Today.swift
//  AllEnds
//

import Domain
import Navigation
import SwiftUI
import Today
import TodayInterface

extension AppContainer {
    /// Today 탭의 루트 화면.
    ///
    /// 서버 연결 전이라 샘플을 넘긴다(기능 단계에서 바꾼다).
    func makeTodayView(router: any Routing) -> TodayView {
        TodayView(detail: .sample, router: router)
    }

    /// `TodayRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: TodayRoute, router: any Routing) -> some View {
        switch route {
        case .main:
            makeTodayView(router: router)
        }
    }
}
