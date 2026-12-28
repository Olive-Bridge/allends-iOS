//
//  MyPrayerDemoApp.swift
//  MyPrayerDemo
//
//  MyPrayer 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  MyPrayer 범위에서만 흉내 낸다. 기기 기록 대신 DomainTesting 의 메모리 대역에 기록을 넣어 둔다.
//  기도 알림도 메모리 대역(`StubReminderController`)이라 실제로 예약하지 않는다.
//

import DesignSystem
import Domain
import DomainTesting
import Foundation
import MyPrayer
import MyPrayerInterface
import Navigation
import SwiftUI

@main
struct MyPrayerDemoApp: App {
    @State private var router = Router()
    private let dependencies = DemoDependencies()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                MyPrayerView(viewModel: dependencies.makeMyPrayerViewModel(), router: router)
                    .navigationDestination(for: MyPrayerRoute.self) { route in
                        switch route {
                        case .main:
                            MyPrayerView(viewModel: dependencies.makeMyPrayerViewModel(), router: router)
                        case .prayedCountries:
                            // 국가 상세는 World 피처 화면이라 데모에서는 열리지 않는다.
                            PrayedCountriesView(viewModel: dependencies.makePrayedCountriesViewModel(), router: router)
                        case .monthlyPrayers:
                            MonthlyPrayersView(viewModel: dependencies.makeMonthlyPrayersViewModel())
                        }
                    }
            }
            .theme(.standard)
        }
    }
}

@MainActor
private struct DemoDependencies {
    private let dates: StubCurrentDateProvider
    private let records: InMemoryPrayerRecordRepository
    private let countries: StubCountryRepository
    private let reminders = StubReminderController()

    init() {
        // 샘플 나라는 Debug 빌드에만 있다. Release 데모에서는 '아직' 탭이 불러오지 못한 화면이 된다.
        #if DEBUG
            countries = StubCountryRepository(cachedCountries: CountrySummary.samples)
        #else
            countries = StubCountryRepository()
        #endif
        let today = LocalDate(date: .now, calendar: .current)
        dates = StubCurrentDateProvider(today: today)
        // 오늘부터 거꾸로 며칠 동안 기도한 기록. 연속 기록과 나라별 횟수가 보이도록 나라를 섞는다.
        records = InMemoryPrayerRecordRepository(records: Demo.prayed.enumerated().map { offset, iso2 in
            PrayerRecord(iso2: iso2, date: today.adding(days: -offset))
        } + Demo.earlierDayOffsets.map { offset in
            PrayerRecord(iso2: Demo.earlierISO2, date: today.adding(days: -offset))
        })
    }

    func makeMyPrayerViewModel() -> MyPrayerViewModel {
        MyPrayerViewModel(
            prayerRecords: records,
            countryRepository: countries,
            dateProvider: dates,
            reminders: reminders
        )
    }

    func makePrayedCountriesViewModel() -> PrayedCountriesViewModel {
        PrayedCountriesViewModel(prayerRecords: records, countryRepository: countries, dateProvider: dates)
    }

    func makeMonthlyPrayersViewModel() -> MonthlyPrayersViewModel {
        MonthlyPrayersViewModel(prayerRecords: records, dateProvider: dates)
    }
}

private enum Demo {
    /// 오늘, 어제, 그저께… 순서로 기도한 나라.
    static let prayed = ["KR", "MM", "KR", "NP", "MN", "KR", "FR"]
    /// 월별 기록에 지난 달들이 보이도록 이틀에 한 번씩 더 넣는 기록.
    static let earlierDayOffsets = stride(from: earlierFirstOffset, to: earlierEndOffset, by: earlierStep)
    private static let earlierFirstOffset = 40
    private static let earlierEndOffset = 100
    private static let earlierStep = 2
    static let earlierISO2 = "NP"
}
