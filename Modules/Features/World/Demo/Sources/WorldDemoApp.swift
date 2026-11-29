//
//  WorldDemoApp.swift
//  WorldDemo
//
//  World 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  World 범위에서만 흉내 낸다. 서버 대신 DomainTesting 의 대역이 샘플을 돌려준다(샘플은 Debug 빌드에만 있다).
//

import DesignSystem
import Domain
import DomainTesting
import Foundation
import Navigation
import SwiftUI
import World
import WorldInterface

@main
struct WorldDemoApp: App {
    @State private var router = Router()
    private let countryRepository = DemoData.countryRepository()
    private let preferences = StubAppPreferences(language: .korean)
    private let prayerRecords = InMemoryPrayerRecordRepository()
    private let pinnedCountries = InMemoryPinnedCountryRepository(pinned: DemoData.pinnedISO2s)
    private let dates = StubCurrentDateProvider(today: LocalDate(date: .now, calendar: .current))

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                WorldView(
                    viewModel: WorldViewModel(
                        worldRepository: DemoData.worldRepository(),
                        countryRepository: countryRepository,
                        pinnedCountries: pinnedCountries
                    ),
                    router: router
                )
                .navigationDestination(for: WorldRoute.self) { route in
                    switch route {
                    case let .country(iso2):
                        CountryDetailView(
                            viewModel: CountryDetailViewModel(
                                iso2: iso2,
                                countryRepository: countryRepository,
                                prayerRecords: prayerRecords,
                                pinnedCountries: pinnedCountries,
                                dateProvider: dates,
                                preferences: preferences
                            ),
                            router: router
                        )
                    }
                }
            }
            .theme(.standard)
        }
    }
}

/// 대역이 돌려줄 값. 샘플은 Debug 빌드에만 있어 Release 로 빌드한 데모는 서버 실패 화면을 보인다.
private enum DemoData {
    static func countryRepository() -> StubCountryRepository {
        #if DEBUG
            StubCountryRepository(
                refreshedCountries: .success(CountrySummary.samples),
                refreshedDetails: Dictionary(uniqueKeysWithValues: CountrySummary.samples.map { summary in
                    (summary.iso2, .success(CountryDetail.sample(iso2: summary.iso2)))
                })
            )
        #else
            StubCountryRepository()
        #endif
    }

    static func worldRepository() -> StubWorldRepository {
        #if DEBUG
            StubWorldRepository(refreshed: .success(.sample))
        #else
            StubWorldRepository()
        #endif
    }

    static var pinnedISO2s: [String] {
        #if DEBUG
            CountrySummary.samplePinnedISO2s
        #else
            []
        #endif
    }
}
