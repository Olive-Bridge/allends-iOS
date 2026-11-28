//
//  LangMappingTests.swift
//  DataTests
//

@testable import Data
import Domain
import Networking
import Testing

@Suite("앱 언어 ↔ 서버 lang")
struct LangMappingTests {
    @Test("앱 언어는 원시값이 같은 서버 lang 이 된다", arguments: AppLanguage.allCases)
    func init_appLanguage_keepsRawValue(language: AppLanguage) {
        #expect(Components.Schemas.Lang(language).rawValue == language.rawValue)
    }

    @Test("서버 lang 은 다시 같은 앱 언어가 된다", arguments: AppLanguage.allCases)
    func appLanguage_roundTrips(language: AppLanguage) {
        #expect(Components.Schemas.Lang(language).appLanguage == language)
    }
}
