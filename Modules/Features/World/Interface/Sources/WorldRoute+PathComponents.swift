//
//  WorldRoute+PathComponents.swift
//  WorldInterface
//

public extension WorldRoute {
    /// 딥링크 경로 세그먼트로 Route 를 만든다.
    ///
    /// URL 형식은 이 피처가 소유한다. 탭 세그먼트(`world`)는 App 이 이미 소비했으므로
    /// 이 피처 몫의 세그먼트만 들어온다. 외부 입력이므로 알 수 없는 형식이면 `nil` 이다.
    ///
    ///     ["countries", "KR"] → .country(iso2: "KR")
    init?(pathComponents: [String]) {
        guard pathComponents.first == PathComponent.countries else { return nil }
        let rest = pathComponents.dropFirst()
        guard rest.count == 1, let iso2 = rest.first, !iso2.isEmpty else { return nil }
        self = .country(iso2: iso2)
    }
}

private enum PathComponent {
    static let countries = "countries"
}
