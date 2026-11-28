//
//  AppLanguageMatchingTests.swift
//  SettingsTests
//

import Domain
@testable import Settings
import Testing

@Suite("AppLanguage.matching")
struct AppLanguageMatchingTests {
    @Test(
        "언어 식별자를 7개 언어로 맞춘다",
        arguments: [
            ("ko-KR", AppLanguage.korean),
            ("zh-Hant-TW", .traditionalChinese),
            ("zh-TW", .traditionalChinese),
            ("zh-Hans-CN", .simplifiedChinese),
            ("zh-CN", .simplifiedChinese),
            ("pt-BR", .portuguese),
            ("en-GB", .english),
            ("yue-Hant-HK", .traditionalChinese),
        ]
    )
    func matching_지원언어_해당언어(identifier: String, expected: AppLanguage) {
        #expect(AppLanguage.matching([identifier]) == expected)
    }

    @Test("7개 언어에 없으면 대체 언어다", arguments: ["de", "ja-JP"])
    func matching_지원안함_대체언어(identifier: String) {
        #expect(AppLanguage.matching([identifier]) == AppLanguage.fallback)
    }

    @Test("앞 언어를 지원하지 않으면 다음 선호 언어를 쓴다")
    func matching_첫언어미지원_다음선호언어() {
        #expect(AppLanguage.matching(["de-DE", "ko-KR"]) == .korean)
    }

    @Test("선호 언어 순서를 따른다")
    func matching_여러지원언어_앞선언어() {
        #expect(AppLanguage.matching(["fr-FR", "en-US"]) == .french)
    }
}
