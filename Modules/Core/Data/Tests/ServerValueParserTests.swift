//
//  ServerValueParserTests.swift
//  DataTests
//

@testable import Data
import Foundation
import Testing

@Suite("서버 문자열 값 해석")
struct ServerValueParserTests {
    @Test("Decimal 문자열을 그대로 해석한다", arguments: [
        ("12.34", Decimal(string: "12.34", locale: Locale(identifier: "en_US_POSIX"))),
        ("0", Decimal(0)),
        ("-0.5", Decimal(string: "-0.5", locale: Locale(identifier: "en_US_POSIX"))),
        ("100", Decimal(100)),
    ])
    func decimal_valid_parses(string: String, expected: Decimal?) {
        #expect(ServerValueParser.decimal(string) == expected)
    }

    @Test("지수 표기·로케일 구분자·빈 문자열은 nil", arguments: ["1e5", "1,5", "", ".", "1.", ".5", " 1", "12abc", "-"])
    func decimal_invalid_returnsNil(string: String) {
        #expect(ServerValueParser.decimal(string) == nil)
    }

    @Test("스킴·호스트 없는 주소는 nil", arguments: ["/maps/KR.png", "cdn.example.com/a.png", ""])
    func url_relative_returnsNil(string: String) {
        #expect(ServerValueParser.url(string) == nil)
    }
}
