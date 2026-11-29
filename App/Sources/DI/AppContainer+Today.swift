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
    func makeTodayView(router: any Routing) -> TodayView {
        TodayView(
            viewModel: TodayViewModel(
                todayRepository: todayRepository,
                countryRepository: countryRepository,
                prayerRecords: prayerRecordRepository,
                dateProvider: dateProvider,
                preferences: preferences
            ),
            router: router
        )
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
