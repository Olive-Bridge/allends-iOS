//
//  ProfileNumberFormat.swift
//  CountryProfile
//

import Foundation

/// 국가 수치의 표시 형식.
public nonisolated enum ProfileNumberFormat {
    /// 0~100 비율(서버가 주는 `Decimal`). 소수 첫째 자리로 반올림한 값이 1% 미만이면 소수 첫째 자리까지 쓰고,
    /// 그 이상이면 끝자리 0 을 지운다.
    ///
    /// 예: 0 → "0.0%", 0.8 → "0.8%", 0.96 → "1%", 29.9 → "29.9%", 96 → "96%".
    public static func percent(_ value: Decimal, locale: Locale = .current) -> String {
        percent(double: NSDecimalNumber(decimal: value).doubleValue, locale: locale)
    }

    private static func percent(double value: Double, locale: Locale) -> String {
        let rounded = (value * roundingScale).rounded() / roundingScale
        let fraction = rounded / percentScale
        let style = FloatingPointFormatStyle<Double>.Percent(locale: locale)
        if rounded < 1 {
            return fraction.formatted(style.precision(.fractionLength(1)))
        }
        return fraction.formatted(style.precision(.fractionLength(0 ... 1)))
    }

    /// 사람 수·종족 수. 만 단위 이상은 "48.7만" 처럼 줄인다.
    public static func count(_ value: Int, locale: Locale = .current) -> String {
        let style = IntegerFormatStyle<Int>(locale: locale)
        guard value >= compactThreshold else {
            return value.formatted(style)
        }
        return value.formatted(
            style.notation(.compactName).precision(.significantDigits(1 ... maxSignificantDigits))
        )
    }

    private static let percentScale = 100.0
    /// 소수 첫째 자리 반올림.
    private static let roundingScale = 10.0
    private static let compactThreshold = 10000
    private static let maxSignificantDigits = 4
}
