//
//  CountryShareLinkTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("CountryShareLink")
struct CountryShareLinkTests {
    @Test("앱 언어를 lang 에 넣은 웹 주소를 만든다", arguments: [
        (AppLanguage.korean, "ko"), (.english, "en"), (.spanish, "es"), (.portuguese, "pt"),
        (.simplifiedChinese, "zh-Hans"), (.traditionalChinese, "zh-Hant"), (.french, "fr"),
    ])
    func url_language_isInQuery(language: AppLanguage, code: String) {
        let url = CountryShareLink.url(iso2: "MM", language: language)

        #expect(url?.absoluteString == "https://allends.olivebridge.net/world/countries/MM?lang=\(code)")
    }

    @Test("소문자 나라 코드는 대문자로 넣는다")
    func url_lowercaseISO2_isUppercased() {
        let url = CountryShareLink.url(iso2: "mm", language: .korean)

        #expect(url?.absoluteString == "https://allends.olivebridge.net/world/countries/MM?lang=ko")
    }
}
