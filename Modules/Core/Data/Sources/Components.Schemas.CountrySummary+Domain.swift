//
//  Components.Schemas.CountrySummary+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.CountrySummary {
    func toDomain() -> Domain.CountrySummary {
        Domain.CountrySummary(iso2: iso2, m49Region: m49Region, m49Subregion: m49Subregion)
    }
}
