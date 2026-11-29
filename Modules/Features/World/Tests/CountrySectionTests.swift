//
//  CountrySectionTests.swift
//  WorldTests
//

import Foundation
import Testing
@testable import World

@Suite("CountrySection")
struct CountrySectionTests {
    private let names = ["A": "가나", "B": "그리스", "C": "기니", "D": "몽골", "E": "1번국", "F": "中國"]

    private func name(_ iso2: String) -> String {
        names[iso2] ?? iso2
    }

    @Test("같은 초성 안은 이름순이다")
    func make_같은초성_이름순() {
        let sections = make(["C", "A", "B"])

        #expect(sections.map(\.key) == ["ㄱ"])
        #expect(sections.first?.iso2s == ["A", "B", "C"])
    }

    @Test("색인 목록 밖 키는 정렬해 맨 뒤에 둔다")
    func make_색인밖키_맨뒤에정렬() {
        let sections = make(["F", "E", "D", "A"])

        #expect(sections.map(\.key) == ["ㄱ", "ㅁ", IndexKey.fallback, "中"])
    }

    @Test("나라가 없는 키는 섹션을 만들지 않는다")
    func make_빈키_섹션없음() {
        let sections = make(["D"])

        #expect(sections.map(\.key) == ["ㅁ"])
    }

    @Test("영어는 A~Z 색인으로 묶고 대소문자를 가리지 않고 정렬한다")
    func make_영어_라틴색인과사전순() {
        let names = ["X": "brazil", "Y": "Bahamas", "Z": "Angola"]

        let sections = CountrySection.make(
            iso2s: ["X", "Y", "Z"],
            keys: IndexKey.keys(for: Self.english),
            locale: Self.english
        ) { names[$0] ?? $0 }

        #expect(sections.map(\.key) == ["A", "B"])
        #expect(sections.last?.iso2s == ["Y", "X"])
    }

    @Test("프랑스어는 악센트가 있는 글자를 같은 글자 자리에 정렬한다")
    func make_프랑스어_악센트글자를같은자리에정렬() {
        let names = ["EC": "Équateur", "EG": "Égypte", "ES": "Espagne", "ER": "Érythrée"]

        let sections = CountrySection.make(
            iso2s: ["ES", "EC", "ER", "EG"],
            keys: IndexKey.keys(for: Self.french),
            locale: Self.french
        ) { names[$0] ?? $0 }

        #expect(sections.map(\.key) == ["E"])
        #expect(sections.first?.iso2s == ["EG", "EC", "ER", "ES"])
    }

    /// 한국어 이름표(`names`)와 초성 색인으로 묶는다.
    private func make(_ iso2s: [String]) -> [CountrySection] {
        CountrySection.make(iso2s: iso2s, keys: IndexKey.koreanKeys, locale: Self.korean, name: name)
    }

    private static let korean = Locale(identifier: "ko")
    private static let english = Locale(identifier: "en")
    private static let french = Locale(identifier: "fr")
}
