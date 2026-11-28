//
//  Components.Schemas.CountryDetailResponse+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.CountryDetailResponse {
    /// - Throws: 비율·주소·날짜·언어를 해석하지 못하면 `.invalidData`.
    func toDomain() throws(CountryError) -> CountryDetail {
        try CountryDetail(
            iso2: iso2,
            m49Region: m49Region,
            m49Subregion: m49Subregion,
            stats: stats?.toDomain(),
            content: content?.toDomain(),
            sources: sources,
            photo: photo?.toDomain(),
            map: map.toDomain(),
            attribution: attribution.toDomain()
        )
    }
}
