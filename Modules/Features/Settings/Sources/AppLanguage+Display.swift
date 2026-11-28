//
//  AppLanguage+Display.swift
//  Settings
//

import Domain
import Foundation

extension AppLanguage {
    /// 그 언어로 쓴 언어 이름(예: "한국어", "English", "简体中文").
    var endonym: String {
        let locale = Locale(identifier: rawValue)
        let name = locale.localizedString(forIdentifier: rawValue) ?? rawValue
        return name.capitalized(with: locale)
    }

    /// 지금 화면 언어. 기기 선호 언어 목록에서 Domain 의 규칙(`resolve(preferredLanguages:)`)으로 고른다.
    ///
    /// 사용자가 고른 앱 언어(`AppLanguageRepository`)를 읽는 것은 기능 단계에서 연결한다.
    static var current: AppLanguage {
        resolve(preferredLanguages: Locale.preferredLanguages)
    }
}
