//
//  AppTextSizeRangeTests.swift
//  DesignSystemTests
//

@testable import DesignSystem
import SwiftUI
import Testing

@Suite("앱 글자 크기 범위")
struct AppTextSizeRangeTests {
    @Test("고르지 않으면 전 범위라 기기 설정을 따른다")
    func range_nil_coversAllSizes() {
        #expect(AppTextSizeRange.range(for: nil) == DynamicTypeSize.xSmall ... DynamicTypeSize.accessibility5)
    }

    @Test("고른 크기 하나로 고정한다")
    func range_small_pinsToSmall() {
        #expect(AppTextSizeRange.range(for: .small) == DynamicTypeSize.small ... DynamicTypeSize.small)
    }
}
