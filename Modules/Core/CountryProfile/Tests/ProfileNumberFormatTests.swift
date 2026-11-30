//
//  ProfileNumberFormatTests.swift
//  CountryProfileTests
//

import CountryProfile
import Foundation
import Testing

@Suite("ProfileNumberFormat")
struct ProfileNumberFormatTests {
    private let korean = Locale(identifier: "ko_KR")

    @Test("1% 미만은 소수 첫째 자리까지 쓴다")
    func percent_1퍼센트미만_소수한자리() {
        #expect(ProfileNumberFormat.percent(0, locale: korean) == "0.0%")
        #expect(ProfileNumberFormat.percent(0.8, locale: korean) == "0.8%")
    }

    @Test("1% 이상은 소수 첫째 자리 반올림이고 끝자리 0 은 지운다")
    func percent_1퍼센트이상_끝자리0제거() {
        #expect(ProfileNumberFormat.percent(96, locale: korean) == "96%")
        #expect(ProfileNumberFormat.percent(29.9, locale: korean) == "29.9%")
    }

    @Test("반올림해 1% 가 되는 값은 1% 로 쓴다")
    func percent_반올림하면1퍼센트_1퍼센트() {
        #expect(ProfileNumberFormat.percent(0.96, locale: korean) == "1%")
        #expect(ProfileNumberFormat.percent(1, locale: korean) == "1%")
    }

    @Test("만 미만은 그대로 쓴다")
    func count_만미만_그대로() {
        #expect(ProfileNumberFormat.count(13, locale: korean) == "13")
        #expect(ProfileNumberFormat.count(7260, locale: korean) == "7,260")
    }

    @Test("만 이상은 만·억 단위로 줄인다")
    func count_만이상_줄임() {
        #expect(ProfileNumberFormat.count(487_000, locale: korean) == "48.7만")
        #expect(ProfileNumberFormat.count(3_420_000_000, locale: korean) == "34.2억")
    }

    @Test(
        "정수부가 한 자리면 소수부를 두 자리까지만 쓴다",
        arguments: [
            ("ko", 16419, "1.64만"),
            ("ko", 41000, "4.1만"),
            ("ko", 3_638_000_000, "36.38억"),
            ("en", 1_642_000, "1.64M"),
            ("en", 16419, "16.42K"),
            ("fr", 1_642_000, "1,64\u{00A0}M"),
        ]
    )
    func count_정수부한자리_소수두자리(identifier: String, value: Int, expected: String) {
        #expect(ProfileNumberFormat.count(value, locale: Locale(identifier: identifier)) == expected)
    }

    @Test(
        "줄인 정수부가 네 자리면 로케일대로 자릿수 구분 기호를 넣는다",
        arguments: [
            ("ko", 51_530_000, "5,153만"),
            ("zh-Hans", 51_530_000, "5,153万"),
            ("zh-Hant", 12_750_000, "1,275萬"),
            ("en", 51_530_000, "51.53M"),
        ]
    )
    func count_네자리정수부_구분기호(identifier: String, value: Int, expected: String) {
        #expect(ProfileNumberFormat.count(value, locale: Locale(identifier: identifier)) == expected)
    }
}
