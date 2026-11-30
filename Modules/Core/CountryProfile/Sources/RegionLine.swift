//
//  RegionLine.swift
//  CountryProfile
//

import Domain

/// 국가명 아래 지역 줄("동아시아 · 아시아") 만들기.
nonisolated enum RegionLine {
    /// - Parameters:
    ///   - subregion: 서버의 M49 하위 지역 영문 이름. 비어 있을 수 있다.
    ///   - continent: 대륙. 모르는 지역이면 `nil`.
    /// - Returns: 둘 다 있으면 "하위 지역 · 대륙", 하나만 있으면 그것, 둘 다 없으면 빈 문자열.
    static func text(subregion: String, continent: Continent?) -> String {
        let name = M49SubregionName.display(subregion)
        guard let continent else { return name }
        guard !name.isEmpty else { return continent.displayName }
        return String(localized: "\(name) · \(continent.displayName)", bundle: .localizedModule)
    }
}
