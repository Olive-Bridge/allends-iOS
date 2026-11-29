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

    @Test("한자는 병음 첫 글자다", arguments: [("中国", "Z"), ("韓國", "H"), ("美國", "M"), ("澳大利亚", "A"), ("厄瓜多尔", "E")])
    func key_한자_병음첫글자(name: String, expected: String) {
        #expect(IndexKey.key(for: name) == expected)
    }

    @Test("변환기 독음과 다르게 읽는 국가명 첫 글자를 고친다", arguments: ["秘鲁", "秘魯"])
    func key_다르게읽는첫글자_고친독음(name: String) {
        #expect(IndexKey.key(for: name) == "B")
    }

    @Test("중국어 화면만 병음으로 정렬하고 다른 언어는 이름 그대로다")
    func sortName_언어별_정렬이름() {
        #expect(IndexKey.sortName(for: "巴西", locale: Locale(identifier: "zh-Hans")) == "ba xi")
        #expect(IndexKey.sortName(for: "Brésil", locale: Locale(identifier: "fr")) == "Brésil")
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
        ("ko", IndexKey.koreanKeys), ("en", IndexKey.latinKeys), ("fr", IndexKey.latinKeys), ("es", IndexKey.latinKeys),
        ("pt", IndexKey.latinKeys), ("zh-Hans", IndexKey.chineseKeys), ("zh-Hant", IndexKey.chineseKeys),
    ])
    func keys_앱언어locale_색인목록(identifier: String, expected: [String]) {
        #expect(IndexKey.keys(for: Locale(identifier: identifier)) == expected)
    }

    @Test("중국어 색인은 병음이 시작할 수 없는 I·U·V 를 뺀다")
    func chineseKeys_병음_IUV제외() {
        #expect(IndexKey.chineseKeys.count == 23)
        #expect(!IndexKey.chineseKeys.contains("I"))
    }

    @Test("병음으로 바꾼 이름의 키는 원래 이름의 키와 같다", arguments: ["秘魯", "中國", "澳大利亚", "厄瓜多尔"])
    func key_병음이름_원래키와같음(name: String) {
        #expect(IndexKey.key(for: IndexKey.romanized(name)) == IndexKey.key(for: name))
    }
}
