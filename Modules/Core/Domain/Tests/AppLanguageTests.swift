//
//  AppLanguageTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("AppLanguage")
struct AppLanguageTests {
    @Test("원시값은 서버 lang 값과 같은 7개다")
    func rawValues_matchServerLanguages() {
        #expect(AppLanguage.allCases.map(\.rawValue) == ["ko", "en", "es", "pt", "zh-Hans", "zh-Hant", "fr"])
    }

    @Test("없는 언어의 대체 언어는 영어다")
    func fallback_isEnglish() {
        #expect(AppLanguage.fallback == .english)
    }
}
