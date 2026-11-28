//
//  CountryFlagTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("CountryFlag")
struct CountryFlagTests {
    @Test("대문자 두 글자는 국기 이모지가 된다")
    func emoji_대문자두글자_국기반환() {
        #expect(CountryFlag.emoji(iso2: "KR") == "🇰🇷")
        #expect(CountryFlag.emoji(iso2: "MM") == "🇲🇲")
    }

    @Test("소문자이거나 길이가 틀리면 nil 이다", arguments: ["kr", "K", "KOR", "", "K1", "가나"])
    func emoji_소문자또는길이틀림_nil(code: String) {
        #expect(CountryFlag.emoji(iso2: code) == nil)
    }
}
