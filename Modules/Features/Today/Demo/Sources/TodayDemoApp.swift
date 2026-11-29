//
//  TodayDemoApp.swift
//  TodayDemo
//
//  Today 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  Today 범위에서만 흉내 낸다. 서버 대신 DomainTesting 의 대역이 샘플을 돌려준다.
//

import DesignSystem
import Domain
import DomainTesting
import Foundation
import Navigation
import SwiftUI
import Today
import TodayInterface

@main
struct TodayDemoApp: App {
    @State private var router = Router()
    private let viewModel = DemoDependencies.makeViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                TodayView(viewModel: viewModel, router: router)
                    .navigationDestination(for: TodayRoute.self) { route in
                        switch route {
                        case .main:
                            TodayView(viewModel: viewModel, router: router)
                        }
                    }
            }
            .theme(.standard)
        }
    }
}

@MainActor
private enum DemoDependencies {
    static func makeViewModel() -> TodayViewModel {
        let today = LocalDate(date: .now, calendar: .current)
        let detail = CountryDetail.sample
        let country = TodayCountry(date: today, iso2: detail.iso2, cycleNumber: 1, isOverride: false)
        return TodayViewModel(
            todayRepository: StubTodayRepository(refreshed: [today: .success(country)]),
            countryRepository: StubCountryRepository(refreshedDetails: [detail.iso2: .success(detail)]),
            dateProvider: StubCurrentDateProvider(today: today),
            preferences: StubAppPreferences(language: .korean)
        )
    }
}
