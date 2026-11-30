//
//  AppTextSizeDynamicTypeSizeTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Domain
import SwiftUI
import Testing

@Suite("AppTextSize → DynamicTypeSize")
struct AppTextSizeDynamicTypeSizeTests {
    @Test(
        "고른 글자 크기를 정해진 Dynamic Type 크기로 바꾼다",
        arguments: [
            (AppTextSize.system, DynamicTypeSize?.none),
            (.small, .small),
            (.standard, .large),
            (.large, .xxLarge),
        ]
    )
    func dynamicTypeSize_mapsEachCase(textSize: AppTextSize, expected: DynamicTypeSize?) {
        #expect(textSize.dynamicTypeSize == expected)
    }

    @Test("앱에서 고르는 크기는 접근성 크기에 닿지 않는다")
    func dynamicTypeSize_allCases_belowAccessibility() {
        let sizes = AppTextSize.allCases.compactMap(\.dynamicTypeSize)

        #expect(sizes.allSatisfy { !$0.isAccessibilitySize })
    }
}
