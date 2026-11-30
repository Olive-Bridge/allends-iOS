//
//  AppPreferences.swift
//  AllEnds
//

import Data
import Diagnostics
import Domain
import Observation
import Persistence

/// 화면 모드·글자 크기와 앱 언어. 앱 루트가 이 값으로 다시 그리고, 설정 화면이 바꾼다.
///
/// 화면 모드와 글자 크기는 기기 키-값 저장소(`appearanceMode`·`appTextSize`)에, 언어는 `AppLanguageRepository` 에 둔다.
/// 언어를 바꾸면 화면 문구를 찾을 언어(`AppLocalization`)를 바로 바꾸고, 앱 루트가 그 언어로 다시 그린다.
/// 시스템의 앱 언어 목록(`AppleLanguages`)에도 써서 날짜 고르기 같은 시스템 문구도 다음 실행부터 그 언어를 따르게 한다.
/// 그 뒤 `onLanguageChange` 로 서버 데이터를 다시 받게 한다.
@MainActor
@Observable
final class AppPreferences: AppPreferencesControlling {
    private(set) var appearance: AppearanceMode
    private(set) var textSize: AppTextSize
    private(set) var language: AppLanguage

    @ObservationIgnored private let store: any KeyValueStore
    @ObservationIgnored private let languageRepository: any AppLanguageRepository
    @ObservationIgnored private let reporter: any DiagnosticReporting
    @ObservationIgnored private let applyLanguage: (AppLanguage) -> Void
    @ObservationIgnored private let writeSystemLanguage: (AppLanguage) -> Void
    @ObservationIgnored private let onLanguageChange: (AppLanguage) -> Void

    /// - Parameters:
    ///   - applyLanguage: 화면 문구·형식을 이 언어로 찾게 한다. 앱은 `AppLocalization.setLanguageCode` 를 쓴다.
    ///     처음 만들 때와 언어를 바꿀 때 부르고, 언어를 바꿀 때는 `onLanguageChange` 보다 먼저 부른다
    ///     (그 뒤의 알림 다시 예약이 새 언어 문구를 쓰도록).
    ///   - writeSystemLanguage: 시스템의 앱 언어 목록에 쓴다. 앱은 `UserDefaults.standard` 의 `AppleLanguages` 에 쓴다.
    ///   - onLanguageChange: 언어를 바꾼 뒤 부른다. 설정 다시 받기·하루치 준비·토픽 바꾸기를 건다.
    init(
        store: any KeyValueStore,
        languageRepository: any AppLanguageRepository,
        reporter: any DiagnosticReporting,
        applyLanguage: @escaping (AppLanguage) -> Void,
        writeSystemLanguage: @escaping (AppLanguage) -> Void,
        onLanguageChange: @escaping (AppLanguage) -> Void
    ) {
        self.store = store
        self.languageRepository = languageRepository
        self.reporter = reporter
        self.applyLanguage = applyLanguage
        self.writeSystemLanguage = writeSystemLanguage
        self.onLanguageChange = onLanguageChange
        let language = languageRepository.currentLanguage()
        self.language = language
        applyLanguage(language)
        do {
            appearance = try store.value(for: SettingKeys.appearanceMode)
        } catch {
            // 해석할 수 없는 값(옛 형식 등)은 보고하고 기본값으로 둔다. 다음에 고르면 덮어쓴다.
            reporter.reportPersistenceFailure(error)
            appearance = SettingKeys.appearanceMode.defaultValue
        }
        do {
            textSize = try store.value(for: SettingKeys.appTextSize)
        } catch {
            // 화면 모드와 같다. 해석할 수 없는 값은 보고하고 기기 설정을 따른다.
            reporter.reportPersistenceFailure(error)
            textSize = SettingKeys.appTextSize.defaultValue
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

    func setTextSize(_ textSize: AppTextSize) {
        guard textSize != self.textSize else { return }
        self.textSize = textSize
        do {
            try store.setValue(textSize, for: SettingKeys.appTextSize)
        } catch {
            // 화면은 바꾼 값을 그대로 쓴다. 다음 실행에서 이전 값으로 돌아갈 수 있어 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }

    func setLanguage(_ language: AppLanguage) {
        guard language != self.language else { return }
        self.language = language
        applyLanguage(language)
        languageRepository.setLanguage(language)
        writeSystemLanguage(language)
        onLanguageChange(language)
    }
}

private enum SettingKeys {
    static let appearanceMode = SettingKey<AppearanceMode>(name: "appearanceMode", defaultValue: .system)
    static let appTextSize = SettingKey<AppTextSize>(name: "appTextSize", defaultValue: .system)
}
