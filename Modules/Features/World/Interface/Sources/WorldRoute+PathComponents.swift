//
//  WorldRoute+PathComponents.swift
//  WorldInterface
//

public extension WorldRoute {
    /// 딥링크 경로 세그먼트로 Route 를 만든다.
    ///
    /// URL 형식은 이 피처가 소유한다. 탭 세그먼트(`world`)는 App 이 이미 소비했으므로
    /// 이 피처 몫의 세그먼트만 들어온다. 외부 입력이므로 알 수 없는 형식이면 `nil` 이다.
    /// 나라 코드는 대문자로 바꾼 뒤 A~Z 두 글자만 받는다(서버가 받는 형식).
    ///
    ///     ["countries", "KR"] → .country(iso2: "KR")
    ///     ["countries", "kr"] → .country(iso2: "KR")
    init?(pathComponents: [String]) {
        guard pathComponents.first == PathComponent.countries else { return nil }
        let rest = pathComponents.dropFirst()
        guard rest.count == 1, let code = rest.first, let iso2 = Self.iso2(from: code) else { return nil }
        self = .country(iso2: iso2)
    }

    /// 대문자 ISO 3166-1 alpha-2. 형식이 아니면 `nil`.
    ///
    /// 대문자로 바꾸기 전에 ASCII 영문자 두 글자인지 본다. 바꾼 뒤에 보면 `ß`→`SS`, `ﬀ`→`FF` 처럼
    /// 한 글자가 두 글자로 늘어나 통과한다.
    private static func iso2(from code: String) -> String? {
        let scalars = code.unicodeScalars
        guard scalars.count == ISO2.length,
              scalars.allSatisfy({ ISO2.upper.contains($0) || ISO2.lower.contains($0) })
        else { return nil }
        return code.uppercased()
    }
}

private enum PathComponent {
    static let countries = "countries"
}

private enum ISO2 {
    static let length = 2
    static let upper = UnicodeScalar("A") ... UnicodeScalar("Z")
    static let lower = UnicodeScalar("a") ... UnicodeScalar("z")
}
