//
//  WorldDemoApp.swift
//  WorldDemo
//
//  World 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  World 범위에서만 흉내 낸다.
//

import DesignSystem
import Domain
import Navigation
import SwiftUI
import World
import WorldInterface

@main
struct WorldDemoApp: App {
    @State private var router = Router()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                WorldView(
                    summary: .sample,
                    countries: CountrySummary.samples,
                    pinnedISO2s: CountrySummary.samplePinnedISO2s,
                    router: router
                )
                .navigationDestination(for: WorldRoute.self) { route in
                    switch route {
                    case let .country(iso2):
                        CountryDetailView(
                            detail: CountryDetail.sample(iso2: iso2),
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
