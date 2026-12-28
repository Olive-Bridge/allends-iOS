//
//  CountryNameOrderTests.swift
//  MyPrayerTests
//

import Foundation
@testable import MyPrayer
import Testing

@Suite("CountryNameOrder")
struct CountryNameOrderTests {
    @Test("한국어는 가나다순이다")
    func sorted_korean_ordersByKoreanName() {
        let result = CountryNameOrder.sorted(["JP", "GH", "NP"], locale: Locale(identifier: "ko"))

        #expect(result.map(\.iso2) == ["GH", "NP", "JP"])
    }

    @Test("같은 나라라도 영어에서는 영어 이름순이다")
    func sorted_english_ordersByEnglishName() {
        let result = CountryNameOrder.sorted(["NP", "JP", "GH"], locale: Locale(identifier: "en"))

        #expect(result.map(\.iso2) == ["GH", "JP", "NP"])
    }

    @Test("번체는 획순이 아니라 세계 탭과 같은 병음순이다")
    func sorted_traditionalChinese_ordersByPinyin() {
        let result = CountryNameOrder.sorted(["CN", "JP", "PE", "FR", "BR"], locale: Locale(identifier: "zh-Hant"))

        #expect(result.map(\.iso2) == ["BR", "PE", "FR", "JP", "CN"])
    }
}
