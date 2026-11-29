//
//  AppPreferences.swift
//  AllEnds
//

import Data
import DesignSystem
import Diagnostics
import Domain
import Observation
import Persistence

/// 화면 모드와 앱 언어. 앱 루트가 이 값으로 다시 그리고, 설정 화면이 바꾼다.
///
/// 화면 모드는 기기 키-값 저장소(`appearanceMode`)에, 언어는 `AppLanguageRepository` 에 둔다.
/// 언어를 바꾸면 화면 문구를 찾을 언어(`AppLocalization`)를 바로 바꾸고, 앱 루트가 그 언어로 다시 그린다.
/// 시스템의 앱 언어 목록(`AppleLanguages`)에도 써서 날짜 고르기 같은 시스템 문구도 다음 실행부터 그 언어를 따르게 한다.
/// 그 뒤 `onLanguageChange` 로 서버 데이터를 다시 받게 한다.
@MainActor
@Observable
final class AppPreferences: AppPreferencesControlling {
    private(set) var appearance: AppearanceMode
    private(set) var language: AppLanguage

    @ObservationIgnored private let store: any KeyValueStore
    @ObservationIgnored private let languageRepository: any AppLanguageRepository
    @ObservationIgnored private let reporter: any DiagnosticReporting
    @ObservationIgnored private let writeSystemLanguage: (AppLanguage) -> Void
    @ObservationIgnored private let onLanguageChange: (AppLanguage) -> Void

    /// - Parameters:
    ///   - writeSystemLanguage: 시스템의 앱 언어 목록에 쓴다. 앱은 `UserDefaults.standard` 의 `AppleLanguages` 에 쓴다.
    ///   - onLanguageChange: 언어를 바꾼 뒤 부른다. 설정 다시 받기·하루치 준비·토픽 바꾸기를 건다.
    init(
        store: any KeyValueStore,
        languageRepository: any AppLanguageRepository,
        reporter: any DiagnosticReporting,
        writeSystemLanguage: @escaping (AppLanguage) -> Void,
        onLanguageChange: @escaping (AppLanguage) -> Void
    ) {
        self.store = store
        self.languageRepository = languageRepository
        self.reporter = reporter
        self.writeSystemLanguage = writeSystemLanguage
        self.onLanguageChange = onLanguageChange
        let language = languageRepository.currentLanguage()
        self.language = language
        AppLocalization.setLanguageCode(language.rawValue)
        do {
            appearance = try store.value(for: SettingKeys.appearanceMode)
        } catch {
            // 해석할 수 없는 값(옛 형식 등)은 보고하고 기본값으로 둔다. 다음에 고르면 덮어쓴다.
            reporter.reportPersistenceFailure(error)
            appearance = SettingKeys.appearanceMode.defaultValue
        }
    }

    func setAppearance(_ appearance: AppearanceMode) {
        guard appearance != self.appearance else { return }
        self.appearance = appearance
        do {
            try store.setValue(appearance, for: SettingKeys.appearanceMode)
        } catch {
            // 화면은 바꾼 값을 그대로 쓴다. 다음 실행에서 이전 값으로 돌아갈 수 있어 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }

    func setLanguage(_ language: AppLanguage) {
        guard language != self.language else { return }
        self.language = language
        AppLocalization.setLanguageCode(language.rawValue)
        languageRepository.setLanguage(language)
        writeSystemLanguage(language)
        onLanguageChange(language)
    }
}

private enum SettingKeys {
    static let appearanceMode = SettingKey<AppearanceMode>(name: "appearanceMode", defaultValue: .system)
}
