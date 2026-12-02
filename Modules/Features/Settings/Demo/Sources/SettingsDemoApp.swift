//
//  SettingsDemoApp.swift
//  SettingsDemo
//
//  Settings 만 띄우는 데모 앱. 앱의 RootView 가 하는 일(스택 생성, Route → 화면 매핑)을
//  Settings 범위에서만 흉내 낸다. 서버·앱 설정 대신 DomainTesting 의 대역을 쓴다.
//

import DesignSystem
import Domain
import DomainTesting
import Foundation
import Navigation
import Settings
import SettingsInterface
import SwiftUI

@main
struct SettingsDemoApp: App {
    @State private var router = Router()
    @State private var preferences = StubAppPreferences(language: .korean)
    private let config = StubConfigRepository(cached: DemoValue.config)
    /// 신고는 늘 성공한다. 국가 목록은 비어 있어 나라 고르기에 안내 문구가 보인다.
    private let reports = StubReportRepository(now: { Date() })
    private let countries = StubCountryRepository()
    private let reportSentNotice = ReportSentNotice()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                settingsView
                    .navigationDestination(for: SettingsRoute.self) { route in
                        switch route {
                        case .main:
                            settingsView
                        case .language:
                            LanguageSelectionView(viewModel: LanguageSelectionViewModel(preferences: preferences))
                        case .report:
                            ReportView(
                                viewModel: ReportViewModel(
                                    reportRepository: reports,
                                    countryRepository: countries,
                                    sentNotice: reportSentNotice,
                                    now: { Date() }
                                ),
                                router: router
                            )
                        case .privacyPolicy:
                            PrivacyPolicyView(language: preferences.language)
                        }
                    }
            }
            .theme(.standard)
            .preferredColorScheme(DemoValue.colorScheme(for: preferences.appearance))
        }
    }

    private var settingsView: SettingsView {
        SettingsView(
            viewModel: SettingsViewModel(
                appVersion: DemoValue.appVersion,
                configRepository: config,
                reportSentNotice: reportSentNotice,
                preferences: preferences
            ),
            router: router
        )
    }
}

private enum DemoValue {
    static let appVersion = "1.0.0"
    /// 최신 1.1.0 이라 버전 줄에 업데이트가 보인다. 데모에는 App Store 페이지가 없어 앱 번들 주소를 넣는다.
    static let config: AppConfig? = {
        guard
            let minimum = AppVersion(string: "1.0.0"),
            let latest = AppVersion(string: "1.1.0")
        else { return nil }
        return AppConfig(
            update: UpdatePolicy(minimumVersion: minimum, latestVersion: latest, storeURL: Bundle.main.bundleURL),
            notices: []
        )
    }()

    static func colorScheme(for mode: AppearanceMode) -> ColorScheme? {
        switch mode {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
