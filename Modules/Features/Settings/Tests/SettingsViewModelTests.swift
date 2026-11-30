//
//  SettingsViewModelTests.swift
//  SettingsTests
//

import Domain
import DomainTesting
import Foundation
@testable import Settings
import Testing

@MainActor
@Suite("SettingsViewModel")
struct SettingsViewModelTests {
    private let preferences = StubAppPreferences(appearance: .system, language: .korean)
    private let sentNotice = ReportSentNotice()

    @Test("화면 모드를 바꾸면 앱 설정에 쓴다")
    func setAppearance_writesPreferences() {
        let viewModel = makeViewModel()

        viewModel.setAppearance(.dark)

        #expect(preferences.appearance == .dark)
    }

    @Test("글자 크기를 바꾸면 앱 설정에 쓰고 그 값을 보인다")
    func setTextSize_writesPreferences() {
        let viewModel = makeViewModel()

        viewModel.setTextSize(.large)

        #expect(preferences.textSize == .large)
        #expect(viewModel.textSize == .large)
    }

    @Test("저장된 설정의 최신 버전으로 버전 줄을 정한다")
    func load_cachedConfig_setsVersionStatus() async throws {
        let version = try #require(AppVersion(string: "1.0.0"))
        let url = URL(filePath: "/store")
        let policy = UpdatePolicy(minimumVersion: version, latestVersion: version, storeURL: url)
        let viewModel = makeViewModel(config: StubConfigRepository(cached: AppConfig(update: policy, notices: [])))

        await viewModel.load()

        #expect(viewModel.versionStatus == .upToDate(current: "1.0.0"))
    }

    @Test("설정을 읽기 전에는 현재 버전만 보인다")
    func init_beforeLoad_unknown() {
        #expect(makeViewModel().versionStatus == .unknown(current: "1.0.0"))
    }

    @Test("언어를 고르면 앱 설정에 쓴다")
    func select_writesPreferences() {
        let viewModel = LanguageSelectionViewModel(preferences: preferences)

        viewModel.select(.spanish)

        #expect(preferences.language == .spanish)
        #expect(viewModel.selection == .spanish)
    }

    @Test("신고 화면이 보냈다고 남기면 한 번만 알린다")
    func takeReportSent_afterPost_isTrueOnce() {
        let viewModel = makeViewModel()

        sentNotice.post()

        #expect(viewModel.takeReportSent())
        #expect(!viewModel.takeReportSent())
    }

    @Test("보낸 신고가 없으면 알리지 않는다")
    func takeReportSent_nothingPosted_isFalse() {
        #expect(!makeViewModel().takeReportSent())
    }

    private func makeViewModel(config: StubConfigRepository = StubConfigRepository()) -> SettingsViewModel {
        SettingsViewModel(
            appVersion: "1.0.0",
            configRepository: config,
            reportSentNotice: sentNotice,
            preferences: preferences
        )
    }
}
