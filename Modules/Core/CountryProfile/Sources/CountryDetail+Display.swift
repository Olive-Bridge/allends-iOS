//
//  CountryDetail+Display.swift
//  CountryProfile
//

import Domain
import Foundation

public extension CountryDetail {
    /// 앱 언어의 국가명. 화면은 `@Environment(\.locale)` 을 넘긴다(앱 루트가 앱 언어로 정한다).
    nonisolated func displayName(locale: Locale) -> String {
        Self.displayName(iso2: iso2, locale: locale)
    }

    /// `locale` 언어의 국가명. 시스템이 모르는 코드면 코드를 그대로 쓴다.
    nonisolated static func displayName(iso2: String, locale: Locale) -> String {
        locale.localizedString(forRegionCode: iso2) ?? iso2
    }
}
