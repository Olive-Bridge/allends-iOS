//
//  Components.Schemas.StatsOut+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.StatsOut {
    /// - Throws: 비율을 해석하지 못하면 `.invalidData`.
    func toDomain() throws(CountryError) -> CountryStats {
        guard
            let unreachedPopulation = unreachedPopulation.toDomain(),
            let unreachedGroups = unreachedGroups.toDomain()
        else {
            throw .invalidData
        }
        var shares: [ReligionShare] = []
        for share in religions {
            guard let percent = ServerValueParser.decimal(share.pct) else {
                throw .invalidData
            }
            shares.append(ReligionShare(religion: share.key.domain, percent: percent))
        }
        return CountryStats(
            population: population,
            unreachedPopulation: unreachedPopulation,
            unreachedGroups: unreachedGroups,
            primaryReligion: primaryReligion.domain,
            religions: shares,
            fetchedAt: fetchedAt
        )
    }
}
