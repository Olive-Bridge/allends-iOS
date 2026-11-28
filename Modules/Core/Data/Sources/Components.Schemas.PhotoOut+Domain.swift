//
//  Components.Schemas.PhotoOut+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.PhotoOut {
    /// - Throws: 주소를 해석하지 못하면 `.invalidData`.
    func toDomain() throws(CountryError) -> CountryPhoto {
        guard
            let url = ServerValueParser.url(url),
            let photographerURL = ServerValueParser.url(photographerUrl),
            let sourceURL = ServerValueParser.url(sourceUrl)
        else {
            throw .invalidData
        }
        return CountryPhoto(
            url: url,
            width: width,
            height: height,
            photographerName: photographerName,
            photographerURL: photographerURL,
            sourceURL: sourceURL
        )
    }
}
