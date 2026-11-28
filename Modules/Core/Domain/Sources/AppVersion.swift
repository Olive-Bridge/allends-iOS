//
//  AppVersion.swift
//  Domain
//

/// 점으로 나눈 정수 버전(`1.2.3`). 빠진 자리는 0 으로 본다(`1.2` == `1.2.0`).
///
/// 서버는 최소·최신 버전만 주고 비교는 앱이 한다(기획서 "Remote config").
public struct AppVersion: Hashable, Comparable, Sendable, CustomStringConvertible {
    /// 끝의 0 을 뺀 자리값. 같은 버전이 같은 값이 되게 한다.
    private let components: [Int]

    /// 숫자와 점만 받는다. 빈 자리(`1..2`)나 숫자 밖의 문자(`1.2-beta`)는 `nil`.
    public init?(string: String) {
        let parts = string.split(separator: Format.separator, omittingEmptySubsequences: false)
        var numbers: [Int] = []
        for part in parts {
            guard !part.isEmpty, part.allSatisfy({ $0.isASCII && $0.isNumber }), let number = Int(part) else {
                return nil
            }
            numbers.append(number)
        }
        while numbers.last == 0 {
            numbers.removeLast()
        }
        components = numbers
    }

    public var description: String {
        components.isEmpty ? Format.zero : components.map(String.init).joined(separator: String(Format.separator))
    }

    public static func < (lhs: AppVersion, rhs: AppVersion) -> Bool {
        let count = max(lhs.components.count, rhs.components.count)
        for index in 0 ..< count {
            let left = index < lhs.components.count ? lhs.components[index] : 0
            let right = index < rhs.components.count ? rhs.components[index] : 0
            if left != right {
                return left < right
            }
        }
        return false
    }
}

private enum Format {
    static let separator: Character = "."
    static let zero = "0"
}
