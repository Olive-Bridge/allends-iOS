//
//  ProfileNumberFormat.swift
//  CountryProfile
//

import DesignSystem
import Foundation

/// 국가 수치의 표시 형식.
public nonisolated enum ProfileNumberFormat {
    /// 0~100 비율(서버가 주는 `Decimal`). 소수 첫째 자리로 반올림한 값이 1% 미만이면 소수 첫째 자리까지 쓰고,
    /// 그 이상이면 끝자리 0 을 지운다.
    ///
    /// 예: 0 → "0.0%", 0.8 → "0.8%", 0.96 → "1%", 29.9 → "29.9%", 96 → "96%".
    public static func percent(_ value: Decimal, locale: Locale = AppLocalization.locale) -> String {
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

    /// 사람 수·종족 수. 만 단위 이상은 "48.7만", "5,153만" 처럼 줄인다.
    ///
    /// 소수부는 두 자리까지다. 정수부가 한 자리면 유효 숫자 4개가 소수 세 자리가 되어("1.642만")
    /// 자릿수 구분 기호처럼 읽히므로, 그때만 유효 숫자를 하나 줄인다("1.64만").
    public static func count(_ value: Int, locale: Locale = AppLocalization.locale) -> String {
        let style = IntegerFormatStyle<Int>(locale: locale)
        guard value >= compactThreshold else {
            return value.formatted(style)
        }
        var compact = compacted(value, style: style, significantDigits: maxSignificantDigits)
        if fractionLength(compact, locale: locale) > maxFractionLength {
            compact = compacted(value, style: style, significantDigits: maxSignificantDigits - 1)
        }
        return grouped(compact, style: style)
    }

    private static func compacted(_ value: Int, style: IntegerFormatStyle<Int>, significantDigits: Int) -> String {
        value.formatted(style.notation(.compactName).precision(.significantDigits(1 ... significantDigits)))
    }

    /// 축약 문구에서 소수 구분 기호 뒤에 이어진 숫자 개수. 소수부가 없으면 0.
    private static func fractionLength(_ compact: String, locale: Locale) -> Int {
        guard let separator = locale.decimalSeparator,
              let range = compact.range(of: separator)
        else {
            return 0
        }
        return compact[range.upperBound...].prefix(while: \.isNumber).count
    }

    /// 축약 표기는 네 자리 정수부에 자릿수 구분 기호를 넣지 않는다("5153만").
    /// 정수부를 같은 로케일의 정수 형식으로 다시 써서, 구분 기호를 넣을지도 로케일이 정하게 한다.
    /// 소수부는 두 자리를 넘지 않으므로, 네 자리 이상 이어진 숫자는 정수부뿐이다.
    private static func grouped(_ compact: String, style: IntegerFormatStyle<Int>) -> String {
        guard let range = compact.firstRange(of: /[0-9]{4,}/),
              let integer = Int(compact[range])
        else {
            return compact
        }
        return compact.replacingCharacters(in: range, with: integer.formatted(style))
    }

    private static let percentScale = 100.0
    /// 소수 첫째 자리 반올림.
    private static let roundingScale = 10.0
    private static let compactThreshold = 10000
    private static let maxSignificantDigits = 4
    private static let maxFractionLength = 2
}
