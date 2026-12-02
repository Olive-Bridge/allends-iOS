//
//  PrivacyPolicyLinkTests.swift
//  SettingsTests
//

import Domain
import Foundation
@testable import Settings
import Testing

@Suite("PrivacyPolicyLink")
struct PrivacyPolicyLinkTests {
    @Test("앱 언어를 lang 으로 붙인다", arguments: AppLanguage.allCases)
    func url_appendsLanguage(language: AppLanguage) {
        let url = PrivacyPolicyLink.url(language: language)

        #expect(url?.absoluteString == "https://olivebridge.net/allends/privacy.html?lang=\(language.rawValue)")
    }
}
