//
//  IndexKeyTests.swift
//  WorldTests
//

import Foundation
import Testing
@testable import World

@Suite("IndexKey")
struct IndexKeyTests {
    @Test("한글은 초성을 돌려준다", arguments: [("가나", "ㄱ"), ("미얀마", "ㅁ"), ("헝가리", "ㅎ"), ("인도", "ㅇ")])
    func key_한글_초성반환(name: String, expected: String) {
        #expect(IndexKey.key(for: name) == expected)
    }

    @Test("쌍자음은 기본 자음으로 합친다", arguments: [("까", "ㄱ"), ("뚜", "ㄷ"), ("빠", "ㅂ"), ("싸", "ㅅ"), ("짜", "ㅈ")])
    func key_쌍자음_기본자음으로합침(name: String, expected: String) {
        #expect(IndexKey.key(for: name) == expected)
    }

    @Test("라틴 문자는 악센트를 지운 대문자 첫 글자다", arguments: [("éthiopie", "E"), ("Brazil", "B"), ("ñandú", "N")])
    func key_라틴문자_대문자첫글자(name: String, expected: String) {
        #expect(IndexKey.key(for: name) == expected)
    }

    @Test("빈 문자열이나 글자가 아니면 기본 키다", arguments: ["", "1", " "])
    func key_빈문자열_기본키(name: String) {
        #expect(IndexKey.key(for: name) == IndexKey.fallback)
    }

    @Test("한국어 화면은 초성 14개, 그 밖은 A~Z 다")
    func keys_언어별_색인목록() {
        #expect(IndexKey.keys(for: Locale(identifier: "ko_KR")).count == 14)
        #expect(IndexKey.keys(for: Locale(identifier: "en_US")) == IndexKey.latinKeys)
        #expect(IndexKey.latinKeys.count == 26)
    }

    @Test("앱 언어 locale 에 따라 색인 목록을 고른다", arguments: [
        ("ko", true), ("en", false), ("fr", false), ("es", false), ("pt", false), ("zh-Hans", false), ("zh-Hant", false),
    ])
    func keys_앱언어locale_색인목록(identifier: String, isKorean: Bool) {
        let keys = IndexKey.keys(for: Locale(identifier: identifier))

        #expect(keys == (isKorean ? IndexKey.koreanKeys : IndexKey.latinKeys))
    }
}
