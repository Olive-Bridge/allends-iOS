//
//  CountrySectionTests.swift
//  WorldTests
//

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
        let sections = CountrySection.make(iso2s: ["C", "A", "B"], keys: IndexKey.koreanKeys, name: name)

        #expect(sections.map(\.key) == ["ㄱ"])
        #expect(sections.first?.iso2s == ["A", "B", "C"])
    }

    @Test("색인 목록 밖 키는 정렬해 맨 뒤에 둔다")
    func make_색인밖키_맨뒤에정렬() {
        let sections = CountrySection.make(iso2s: ["F", "E", "D", "A"], keys: IndexKey.koreanKeys, name: name)

        #expect(sections.map(\.key) == ["ㄱ", "ㅁ", IndexKey.fallback, "中"])
    }

    @Test("나라가 없는 키는 섹션을 만들지 않는다")
    func make_빈키_섹션없음() {
        let sections = CountrySection.make(iso2s: ["D"], keys: IndexKey.koreanKeys, name: name)

        #expect(sections.map(\.key) == ["ㅁ"])
    }
}
