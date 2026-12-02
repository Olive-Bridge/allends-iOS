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
    @Test("앱 언어를 lang 하나로 붙인다", arguments: AppLanguage.allCases)
    func url_appendsLanguage(language: AppLanguage) throws {
        let url = try #require(PrivacyPolicyLink.url(language: language))
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))

        #expect(components.scheme == "https")
        #expect(components.queryItems == [URLQueryItem(name: "lang", value: language.rawValue)])
    }
}
