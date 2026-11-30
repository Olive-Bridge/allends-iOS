//
//  ColorTokenContrastPairs.swift
//  DesignSystem
//

import SwiftUI

/// 대비 검사를 수행할 토큰 조합 목록.
///
/// 테스트와 진단 프리뷰가 같은 목록을 참조해야, 테스트가 실패했을 때
/// 프리뷰에서 곧바로 원인을 확인할 수 있다.
public enum ColorTokenContrastPairs {
    /// 검사할 전경·배경 토큰 한 쌍과 통과 기준.
    public struct Pair {
        public let name: String
        public let foreground: KeyPath<ColorTokens, Color>
        public let background: KeyPath<ColorTokens, Color>
        public let threshold: Double

        public init(
            name: String,
            foreground: KeyPath<ColorTokens, Color>,
            background: KeyPath<ColorTokens, Color>,
            threshold: Double
        ) {
            self.name = name
            self.foreground = foreground
            self.background = background
            self.threshold = threshold
        }

        /// 아래 목록을 표처럼 한 줄씩 적기 위한 축약형.
        init(
            _ name: String,
            _ foreground: KeyPath<ColorTokens, Color>,
            _ background: KeyPath<ColorTokens, Color>,
            _ threshold: Double
        ) {
            self.init(name: name, foreground: foreground, background: background, threshold: threshold)
        }
    }

    private static let normalText = ColorContrast.Level.aa.threshold(isLargeText: false)
    private static let largeText = ColorContrast.Level.aa.threshold(isLargeText: true)
    private static let nonText = ColorContrast.Level.nonTextThreshold
    /// 강조 바탕 위 보조 글자(`onAccentSecondary`)의 기준. 시안 색(라이트 3.9:1)으로 작은 글자까지 쓰기로 정해
    /// AA(4.5:1)보다 낮춘 값이다(2026-11-30). 다른 글자의 기준은 바꾸지 않는다.
    private static let onAccentSecondaryText = 3.5

    /// 본문 텍스트. 가장 엄격한 기준을 적용한다.
    public static let text: [Pair] = [
        Pair("textPrimary / background", \.textPrimary, \.background, normalText),
        Pair("textPrimary / surface", \.textPrimary, \.surface, normalText),
        Pair("textSecondary / background", \.textSecondary, \.background, normalText),
        Pair("textSecondary / surface", \.textSecondary, \.surface, normalText),
        Pair("accent / background", \.accent, \.background, normalText),
        Pair("accent / surface", \.accent, \.surface, normalText),
        Pair("onAccent / accentFill", \.onAccent, \.accentFill, normalText),
        Pair("onAccent / accentFillPressed", \.onAccent, \.accentFillPressed, normalText),
        Pair("prayerNumber / prayerNumberBackground", \.prayerNumber, \.prayerNumberBackground, normalText),
    ]

    /// 상태 색. 배지·배너처럼 옅은 배경 위에 놓인다.
    public static let status: [Pair] = [
        Pair("success / successSubtle", \.success, \.successSubtle, normalText),
        Pair("warning / warningSubtle", \.warning, \.warningSubtle, normalText),
        Pair("danger / dangerSubtle", \.danger, \.dangerSubtle, normalText),
        Pair("info / infoSubtle", \.info, \.infoSubtle, normalText),
        Pair("accent / accentSubtle", \.accent, \.accentSubtle, normalText),
        // 배너는 상태 색 바탕 위에 onStatus 글자를 둔다.
        Pair("onStatus / success", \.onStatus, \.success, normalText),
        Pair("onStatus / warning", \.onStatus, \.warning, normalText),
        Pair("onStatus / danger", \.onStatus, \.danger, normalText),
        Pair("onStatus / info", \.onStatus, \.info, normalText),
    ]

    /// 보조 텍스트와 비텍스트 요소. 완화된 기준을 적용한다.
    public static let supporting: [Pair] = [
        // 라이트에서 3.9:1. 기획서 색 그대로이고, 작은 글자에도 쓴다(ColorTokens.onAccentSecondary).
        Pair("onAccentSecondary / accentFill", \.onAccentSecondary, \.accentFill, onAccentSecondaryText),
        Pair("textTertiary / background", \.textTertiary, \.background, largeText),
        // 고정한 나라 행, 미전도 기준 박스. 강조 글자는 큰 수치에만 쓴다(ColorTokens.accentTint).
        Pair("accent / accentTint", \.accent, \.accentTint, largeText),
        Pair("textPrimary / accentTint", \.textPrimary, \.accentTint, normalText),
        Pair("textSecondary / accentTint", \.textSecondary, \.accentTint, normalText),
        Pair("borderStrong / surface", \.borderStrong, \.surface, nonText),
        Pair("danger / background", \.danger, \.background, nonText),
    ]

    public static var all: [Pair] {
        text + status + supporting
    }
}
