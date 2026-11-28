//
//  AppLanguageResolveTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("AppLanguage.resolve")
struct AppLanguageResolveTests {
    @Test("기기 언어 태그를 앱 언어로 바꾼다", arguments: [
        ("ko-KR", AppLanguage.korean),
        ("en-US", .english),
        ("es-419", .spanish),
        ("pt-BR", .portuguese),
        ("pt-PT", .portuguese),
        ("fr-CA", .french),
        ("zh-Hans-CN", .simplifiedChinese),
        ("zh-Hans-US", .simplifiedChinese),
        ("zh-CN", .simplifiedChinese),
        ("zh-SG", .simplifiedChinese),
        ("zh-Hant-TW", .traditionalChinese),
        ("zh-Hant-HK", .traditionalChinese),
        ("zh-TW", .traditionalChinese),
        ("zh-HK", .traditionalChinese),
        ("zh-MO", .traditionalChinese),
        ("yue-Hant-HK", .traditionalChinese),
        ("yue-Hans-CN", .simplifiedChinese),
    ])
    func resolve_tag_returnsLanguage(tag: String, expected: AppLanguage) {
        #expect(AppLanguage.resolve(preferredLanguages: [tag]) == expected)
    }

    @Test("앞의 언어가 없으면 다음 언어를 본다")
    func resolve_firstUnsupported_usesNext() {
        #expect(AppLanguage.resolve(preferredLanguages: ["de-DE", "fr-FR"]) == .french)
    }

    @Test("스크립트·지역 없는 zh 는 Foundation 이 채우는 스크립트(간체)를 따른다")
    func resolve_bareChinese_returnsSimplified() {
        #expect(AppLanguage.resolve(preferredLanguages: ["zh", "ko"]) == .simplifiedChinese)
    }

    @Test("맞는 언어가 없으면 영어다")
    func resolve_noneSupported_returnsFallback() {
        #expect(AppLanguage.resolve(preferredLanguages: ["de-DE", "ja-JP"]) == .english)
    }

    @Test("목록이 비면 영어다")
    func resolve_empty_returnsFallback() {
        #expect(AppLanguage.resolve(preferredLanguages: []) == .english)
    }
}
