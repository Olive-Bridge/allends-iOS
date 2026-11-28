//
//  WorldStatsSnapshot.swift
//  Data
//

import Domain
import Foundation

/// `WorldStats` 의 저장 형식. Joshua Project 수치라 `SnapshotCleaner` 가 어제보다 오래된 것을 지운다.
struct WorldStatsSnapshot: Codable, Sendable {
    let unreachedPopulation: PartOfTotalSnapshot
    let unreachedGroups: PartOfTotalSnapshot
    let languagesWithoutResources: PartOfTotalSnapshot
    /// 문자열 저장 이유는 `PartOfTotalSnapshot` 과 같다.
    let christianPercent: String
    let fetchedAt: Date

    init(_ stats: WorldStats) {
        unreachedPopulation = PartOfTotalSnapshot(stats.unreachedPopulation)
        unreachedGroups = PartOfTotalSnapshot(stats.unreachedGroups)
        languagesWithoutResources = PartOfTotalSnapshot(stats.languagesWithoutResources)
        christianPercent = stats.christianPercent.description
        fetchedAt = stats.fetchedAt
    }

    /// 비율을 해석하지 못하면 `nil`.
    func toDomain() -> WorldStats? {
        guard
            let unreachedPopulation = unreachedPopulation.toDomain(),
            let unreachedGroups = unreachedGroups.toDomain(),
            let languagesWithoutResources = languagesWithoutResources.toDomain(),
            let christianPercent = ServerValueParser.decimal(christianPercent)
        else {
            return nil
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
