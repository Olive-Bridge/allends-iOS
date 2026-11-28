//
//  LocalAppLanguageRepository.swift
//  Data
//

import Diagnostics
import Domain
import Persistence

/// 기기 안 키-값 저장소에 사용자가 고른 언어를 두는 `AppLanguageRepository` 구현.
///
/// 고른 언어가 없으면 기기 선호 언어로 정하되 저장하지 않는다. 사용자가 고르기 전에는 기기 언어를 바꾸면 따라간다.
///
/// 보고 규칙: 저장소 실패와 해석할 수 없는 저장값은 `reportPersistenceFailure(_:)` 로 보고한 뒤,
/// 읽기는 기기 선호 언어로 정하고 쓰기는 그대로 끝낸다.
public struct LocalAppLanguageRepository: AppLanguageRepository {
    private let store: any KeyValueStore
    private let preferredLanguages: @Sendable () -> [String]
    private let reporter: any DiagnosticReporting

    /// - Parameter preferredLanguages: 기기 선호 언어(BCP 47). 앱은 `{ Locale.preferredLanguages }` 를 넘긴다.
    public init(
        store: any KeyValueStore,
        preferredLanguages: @escaping @Sendable () -> [String],
        reporter: any DiagnosticReporting
    ) {
        self.store = store
        self.preferredLanguages = preferredLanguages
        self.reporter = reporter
    }

    public func currentLanguage() -> AppLanguage {
        if let selected = selectedLanguage() {
            return selected
        }
        return AppLanguage.resolve(preferredLanguages: preferredLanguages())
    }

    public func setLanguage(_ language: AppLanguage) {
        do {
            try store.setValue(language.rawValue, for: SettingKeys.selectedLanguage)
        } catch {
            // String 의 JSON 인코딩은 실제로 실패하지 않는다. 키 타입이 바뀌어도 빠뜨리지 않게 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }

    /// 사용자가 고른 언어. 없거나 읽지 못하면 `nil`.
    private func selectedLanguage() -> AppLanguage? {
        let rawValue: String?
        do {
            rawValue = try store.value(for: SettingKeys.selectedLanguage)
        } catch {
            reporter.reportPersistenceFailure(error)
            return nil
        }
        guard let rawValue else {
            return nil
        }
        guard let language = AppLanguage(rawValue: rawValue) else {
            // 앱이 더는 지원하지 않는 언어가 저장돼 있다. 기기 언어로 정하고 보고한다.
            reporter.reportPersistenceFailure(.decodingFailed)
            return nil
        }
        return language
    }
}

private enum SettingKeys {
    static let selectedLanguage = SettingKey<String?>(name: "selectedLanguage", defaultValue: nil)
}
