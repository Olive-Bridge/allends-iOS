//
//  WorldDemoApp.swift
//  WorldDemo
//
//  World 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  World 범위에서만 흉내 낸다. 서버 대신 DomainTesting 의 대역이 샘플을 돌려준다.
//

import DesignSystem
import Domain
import DomainTesting
import Navigation
import SwiftUI
import World
import WorldInterface

@main
struct WorldDemoApp: App {
    @State private var router = Router()
    private let countryRepository = StubCountryRepository(
        refreshedCountries: .success(CountrySummary.samples),
        refreshedDetails: Dictionary(uniqueKeysWithValues: CountrySummary.samples.map { summary in
            (summary.iso2, .success(CountryDetail.sample(iso2: summary.iso2)))
        })
    )
    private let preferences = StubAppPreferences(language: .korean)

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                WorldView(
                    viewModel: WorldViewModel(
                        worldRepository: StubWorldRepository(refreshed: .success(.sample)),
                        countryRepository: countryRepository
                    ),
                    pinnedISO2s: CountrySummary.samplePinnedISO2s,
                    router: router
                )
                .navigationDestination(for: WorldRoute.self) { route in
                    switch route {
                    case let .country(iso2):
                        CountryDetailView(
                            viewModel: CountryDetailViewModel(
                                iso2: iso2,
                                countryRepository: countryRepository,
                                preferences: preferences
                            ),
                            isInitiallyPinned: CountrySummary.samplePinnedISO2s.contains(iso2),
                            router: router
                        )
                    }
                }
            }
            .theme(.standard)
        }
    }
}
