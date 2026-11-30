//
//  SettingsViewModel.swift
//  Settings
//

import Domain
import Observation

/// 설정 탭의 상태. 화면 모드·글자 크기·앱 언어는 앱 전체 설정을 그대로 보이고, 버전 줄은 저장된 설정으로 정한다.
@MainActor
@Observable
public final class SettingsViewModel {
    private(set) var versionStatus: VersionStatus

    @ObservationIgnored private let appVersion: String
    @ObservationIgnored private let configRepository: any ConfigRepository
    @ObservationIgnored private let reportSentNotice: any ReportSentNotifying
    @ObservationIgnored private let preferences: any AppPreferencesControlling

    /// - Parameter appVersion: 설치된 앱 버전(`CFBundleShortVersionString`).
    public init(
        appVersion: String,
        configRepository: any ConfigRepository,
        reportSentNotice: any ReportSentNotifying,
        preferences: any AppPreferencesControlling
    ) {
        self.appVersion = appVersion
        self.configRepository = configRepository
        self.reportSentNotice = reportSentNotice
        self.preferences = preferences
        versionStatus = .unknown(current: appVersion)
    }

    var appearance: AppearanceMode {
        preferences.appearance
    }

    var textSize: AppTextSize {
        preferences.textSize
    }

    var language: AppLanguage {
        preferences.language
    }

    func setAppearance(_ appearance: AppearanceMode) {
        preferences.setAppearance(appearance)
    }

    func setTextSize(_ textSize: AppTextSize) {
        preferences.setTextSize(textSize)
    }

    /// 저장된 설정으로 버전 줄을 정한다. 서버에서 받는 일은 앱 활성화(`AppActivationRefresher`)가 한다.
    func load() async {
        versionStatus = await .make(installed: appVersion, config: configRepository.cachedConfig())
    }

    /// 신고 화면에서 보내고 돌아왔으면 `true` 를 한 번 돌려준다. 화면은 보냈다는 토스트를 띄운다.
    func takeReportSent() -> Bool {
        reportSentNotice.take()
    }
}
