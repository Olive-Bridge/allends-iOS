//
//  Components.Schemas.WorldResponse+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.WorldResponse {
    /// - Throws: 비율을 해석하지 못하면 `.invalidData`.
    func toDomain() throws(WorldError) -> WorldStats {
        guard
            let unreachedPopulation = unreachedPopulation.toDomain(),
            let unreachedGroups = unreachedGroups.toDomain(),
            let languagesWithoutResources = languagesWithoutResources.toDomain(),
            let christianPercent = ServerValueParser.decimal(christianPct)
        else {
            throw .invalidData
        }
        return WorldStats(
            unreachedPopulation: unreachedPopulation,
            unreachedGroups: unreachedGroups,
            languagesWithoutResources: languagesWithoutResources,
            christianPercent: christianPercent,
            fetchedAt: fetchedAt
        )
    }
}
