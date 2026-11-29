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
}
