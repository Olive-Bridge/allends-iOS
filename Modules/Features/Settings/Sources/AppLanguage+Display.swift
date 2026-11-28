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

    /// 지금 화면 언어. OS 가 앱 문구 언어를 고르는 방식과 같게 고른다.
    static var current: AppLanguage {
        matching(Locale.preferredLanguages)
    }

    /// 선호 언어 목록(앞이 우선)에서 7개 언어 중 OS 가 고를 언어.
    ///
    /// OS 는 선호 목록에서 앱이 지원하는 첫 언어로 문구를 보여 준다(["de-DE", "ko-KR"] → 한국어).
    /// 같은 규칙인 `Bundle.preferredLocalizations` 결과를 그대로 쓴다. 언어 코드가 달라도 맞출 수 있고
    /// ("yue-Hant-HK" → 번체), 맞는 언어가 없으면 영어를 돌려준다(대체 언어와 같다).
    static func matching(_ preferences: [String]) -> AppLanguage {
        let identifiers = allCases.map(\.rawValue)
        return Bundle.preferredLocalizations(from: identifiers, forPreferences: preferences)
            .first
            .flatMap(AppLanguage.init(rawValue:)) ?? fallback
    }
}
