//
//  CountryNameCollationTests.swift
//  CountryProfileTests
//

import CountryProfile
import Foundation
import Testing

@Suite("CountryNameCollation")
struct CountryNameCollationTests {
    @Test("중국어 화면만 병음으로 정렬하고 다른 언어는 이름 그대로다")
    func sortName_언어별_정렬이름() {
        #expect(CountryNameCollation.sortName(for: "巴西", locale: Locale(identifier: "zh-Hans")) == "ba xi")
        #expect(CountryNameCollation.sortName(for: "Brésil", locale: Locale(identifier: "fr")) == "Brésil")
    }

    @Test("번체도 획순이 아니라 병음순이고 秘魯는 bì 로 읽는다")
    func isOrdered_번체_병음순() {
        let locale = Locale(identifier: "zh-Hant")
        let sorted = ["中國", "日本", "秘魯", "法國", "巴西"]
            .map { (name: $0, sortName: CountryNameCollation.sortName(for: $0, locale: locale)) }
            .sorted { CountryNameCollation.isOrdered($0.sortName, before: $1.sortName, locale: locale) }

        #expect(sorted.map(\.name) == ["巴西", "秘魯", "法國", "日本", "中國"])
    }
}
