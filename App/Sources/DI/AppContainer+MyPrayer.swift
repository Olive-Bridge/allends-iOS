//
//  AppContainer+MyPrayer.swift
//  AllEnds
//

import MyPrayer
import MyPrayerInterface
import Navigation
import SwiftUI

extension AppContainer {
    /// MyPrayer 탭의 루트 화면.
    func makeMyPrayerView(router: any Routing) -> MyPrayerView {
        MyPrayerView(
            viewModel: MyPrayerViewModel(
                prayerRecords: prayerRecordRepository,
                countryRepository: countryRepository,
                dateProvider: dateProvider,
                reminders: reminderCoordinator
            ),
            router: router
        )
    }

    /// `MyPrayerRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: MyPrayerRoute, router: any Routing) -> some View {
        switch route {
        case .main:
            makeMyPrayerView(router: router)
        case .prayedCountries:
            PrayedCountriesView(
                viewModel: PrayedCountriesViewModel(
                    prayerRecords: prayerRecordRepository,
                    countryRepository: countryRepository,
                    dateProvider: dateProvider
                ),
                router: router
            )
        case .monthlyPrayers:
            MonthlyPrayersView(
                viewModel: MonthlyPrayersViewModel(prayerRecords: prayerRecordRepository, dateProvider: dateProvider)
            )
        }
    }
}
