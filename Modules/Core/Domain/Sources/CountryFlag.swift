//
//  CountryFlag.swift
//  Domain
//

/// ISO 3166-1 alpha-2 코드를 국기 이모지로 바꾼다.
public enum CountryFlag {
    /// 대문자 A~Z 두 글자가 아니면 nil.
    public static func emoji(iso2: String) -> String? {
        let scalars = Array(iso2.unicodeScalars)
        guard scalars.count == codeLength else { return nil }
        var result = String.UnicodeScalarView()
        for scalar in scalars {
            guard (letterA ... letterZ).contains(scalar.value),
                  let indicator = Unicode.Scalar(regionalIndicatorA + scalar.value - letterA)
            else { return nil }
            result.append(indicator)
        }
        return String(result)
    }

    private static let codeLength = 2
    private static let letterA: UInt32 = 0x41
    private static let letterZ: UInt32 = 0x5A
    private static let regionalIndicatorA: UInt32 = 0x1F1E6
}
