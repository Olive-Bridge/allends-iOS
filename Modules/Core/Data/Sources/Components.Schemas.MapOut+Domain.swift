//
//  Components.Schemas.MapOut+Domain.swift
//  Data
//

import Domain
import Foundation
import Networking

extension Components.Schemas.MapOut {
    /// 모르는 배율 키는 무시한다(서버가 배율을 늘려도 앱이 깨지지 않게).
    ///
    /// - Throws: 아는 배율의 주소를 해석하지 못하면 `.invalidData`.
    func toDomain() throws(CountryError) -> CountryMap {
        try CountryMap(
            base: Self.scaled(base.additionalProperties),
            highlight: Self.scaled(highlight.additionalProperties)
        )
    }

    private static func scaled(_ urls: [String: String]) throws(CountryError) -> [ImageScale: URL] {
        var result: [ImageScale: URL] = [:]
        for (key, value) in urls {
            guard let scale = ImageScale(rawValue: key) else {
                continue
            }
            guard let url = ServerValueParser.url(value) else {
                throw .invalidData
            }
            result[scale] = url
        }
        return result
    }
}
