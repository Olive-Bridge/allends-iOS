//
//  CountryShareButtonTests.swift
//  CountryProfileTests
//

@testable import CountryProfile
import Domain
import Foundation
import Testing

@Suite("CountryShareButton")
struct CountryShareButtonTests {
    @Test("화면 로케일이 앱 언어면 그 언어로 공유한다", arguments: AppLanguage.allCases)
    func language_appLanguageLocale_isSameLanguage(language: AppLanguage) {
        #expect(CountryShareButton.language(for: Locale(identifier: language.rawValue)) == language)
    }
}
