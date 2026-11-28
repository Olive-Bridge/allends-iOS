//
//  CountryDetail+Display.swift
//  CountryProfile
//

import Domain
import Foundation

public extension CountryDetail {
    /// 사용자 언어의 국가명.
    nonisolated var displayName: String {
        Self.displayName(iso2: iso2)
    }

    /// 사용자 언어의 국가명. 시스템이 모르는 코드면 코드를 그대로 쓴다.
    nonisolated static func displayName(iso2: String) -> String {
        Locale.current.localizedString(forRegionCode: iso2) ?? iso2
    }
}
