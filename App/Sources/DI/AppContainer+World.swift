//
//  AppContainer+World.swift
//  AllEnds
//

import Domain
import Navigation
import SwiftUI
import World
import WorldInterface

extension AppContainer {
    /// World 탭의 루트 화면.
    func makeWorldView(router: any Routing) -> WorldView {
        WorldView(
            viewModel: WorldViewModel(
                worldRepository: worldRepository,
                countryRepository: countryRepository,
                pinnedCountries: pinnedCountryRepository
            ),
            router: router
        )
    }

    /// `WorldRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: WorldRoute, router: any Routing) -> some View {
        switch route {
        case let .country(iso2):
            CountryDetailView(
                viewModel: CountryDetailViewModel(
                    iso2: iso2,
                    countryRepository: countryRepository,
                    prayerRecords: prayerRecordRepository,
                    pinnedCountries: pinnedCountryRepository,
                    dateProvider: dateProvider,
                    preferences: preferences
                ),
                router: router
            )
        }
    }
}
