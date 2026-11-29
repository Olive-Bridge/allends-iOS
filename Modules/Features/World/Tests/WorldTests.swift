//
//  WorldTests.swift
//  WorldTests
//

import Testing
import WorldInterface

@Suite("WorldRoute+PathComponents")
struct WorldTests {
    @Test("countries 와 ISO2 면 국가 상세 Route 가 된다")
    func init_countriesWithISO2_returnsCountry() {
        #expect(WorldRoute(pathComponents: ["countries", "KR"]) == .country(iso2: "KR"))
    }

    @Test("ISO2 가 없으면 nil 이다")
    func init_countriesWithoutISO2_returnsNil() {
        #expect(WorldRoute(pathComponents: ["countries"]) == nil)
    }

    @Test("ISO2 가 빈 문자열이면 nil 이다")
    func init_emptyISO2_returnsNil() {
        #expect(WorldRoute(pathComponents: ["countries", ""]) == nil)
    }

    @Test("알 수 없는 세그먼트면 nil 이다")
    func init_unknownSegment_returnsNil() {
        #expect(WorldRoute(pathComponents: ["unknown", "KR"]) == nil)
    }

    @Test("세그먼트가 없으면 nil 이다")
    func init_empty_returnsNil() {
        #expect(WorldRoute(pathComponents: []) == nil)
    }

    @Test("세그먼트가 남으면 nil 이다")
    func init_extraSegments_returnsNil() {
        #expect(WorldRoute(pathComponents: ["countries", "KR", "x"]) == nil)
    }

    @Test("소문자 ISO2 는 대문자로 바꾼다")
    func init_lowercaseISO2_uppercases() {
        #expect(WorldRoute(pathComponents: ["countries", "kr"]) == .country(iso2: "KR"))
    }

    @Test("두 글자가 아니거나 영문자가 아니면 nil 이다", arguments: ["KOR", "K", "K1", "12", "가나", "ÉS", "ß", "ﬀ"])
    func init_invalidISO2_returnsNil(code: String) {
        #expect(WorldRoute(pathComponents: ["countries", code]) == nil)
    }
}
