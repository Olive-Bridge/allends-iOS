//
//  Components.Schemas.AttributionOut+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.AttributionOut {
    /// - Throws: 주소를 해석하지 못하면 `.invalidData`.
    func toDomain() throws(CountryError) -> DataAttribution {
        guard let url = ServerValueParser.url(url) else {
            throw .invalidData
        }
        return DataAttribution(text: text, url: url)
    }
}
