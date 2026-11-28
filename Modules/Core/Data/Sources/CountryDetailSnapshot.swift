//
//  CountryDetailSnapshot.swift
//  Data
//

import Domain
import Foundation

/// `CountryDetail` 의 저장 형식. Joshua Project 수치라 `SnapshotCleaner` 가 어제보다 오래된 것을 지운다.
///
/// 열거형(종교, 언어, 배율)은 원시값 문자열로 저장한다. 앱이 그 값을 모르게 되면(앱 업데이트로 case 가 빠짐)
/// `toDomain()` 이 `nil` 이고, 부르는 쪽이 해석 실패로 보고한다. 비율 문자열을 해석하지 못할 때도 같다.
struct CountryDetailSnapshot: Codable, Sendable {
    struct Stats: Codable, Sendable {
        let population: Int
        let unreachedPopulation: PartOfTotalSnapshot
        let unreachedGroups: PartOfTotalSnapshot
        let primaryReligion: String
        let religions: [ReligionShare]
        let fetchedAt: Date
    }

    struct ReligionShare: Codable, Sendable {
        let religion: String
        /// 문자열 저장 이유는 `PartOfTotalSnapshot` 과 같다.
        let percent: String
    }

    struct Content: Codable, Sendable {
        let language: String
        let body: String
        let prayers: [String]
        let writtenOn: LocalDate
        let reviewedOn: LocalDate?
    }

    struct Photo: Codable, Sendable {
        let url: URL
        let width: Int
        let height: Int
        let photographerName: String
        let photographerURL: URL
        let sourceURL: URL
    }

    struct Attribution: Codable, Sendable {
        let text: String
        let url: URL
    }

    let iso2: String
    let m49Region: String
    let m49Subregion: String
    let stats: Stats?
    let content: Content?
    let sources: [String]
    let photo: Photo?
    /// 배율 원시값(`"2x"`) → 주소.
    let mapBase: [String: URL]
    let mapHighlight: [String: URL]
    let attribution: Attribution

    init(_ detail: CountryDetail) {
        iso2 = detail.iso2
        m49Region = detail.m49Region
        m49Subregion = detail.m49Subregion
        stats = detail.stats.map { stats in
            Stats(
                population: stats.population,
                unreachedPopulation: PartOfTotalSnapshot(stats.unreachedPopulation),
                unreachedGroups: PartOfTotalSnapshot(stats.unreachedGroups),
                primaryReligion: stats.primaryReligion.rawValue,
                religions: stats.religions.map {
                    ReligionShare(religion: $0.religion.rawValue, percent: $0.percent.description)
                },
                fetchedAt: stats.fetchedAt
            )
        }
        content = detail.content.map { content in
            Content(
                language: content.language.rawValue,
                body: content.body,
                prayers: content.prayers,
                writtenOn: content.writtenOn,
                reviewedOn: content.reviewedOn
            )
        }
        sources = detail.sources
        photo = detail.photo.map { photo in
            Photo(
                url: photo.url,
                width: photo.width,
                height: photo.height,
                photographerName: photo.photographerName,
                photographerURL: photo.photographerURL,
                sourceURL: photo.sourceURL
            )
        }
        mapBase = Self.rawKeyed(detail.map.base)
        mapHighlight = Self.rawKeyed(detail.map.highlight)
        attribution = Attribution(text: detail.attribution.text, url: detail.attribution.url)
    }

    /// 앱이 모르는 원시값이 있으면 `nil`.
    func toDomain() -> CountryDetail? {
        var domainStats: CountryStats?
        if let stats {
            guard let converted = Self.domainStats(stats) else {
                return nil
            }
            domainStats = converted
        }
        var domainContent: CountryContent?
        if let content {
            guard let language = AppLanguage(rawValue: content.language) else {
                return nil
            }
            domainContent = CountryContent(
                language: language,
                body: content.body,
                prayers: content.prayers,
                writtenOn: content.writtenOn,
                reviewedOn: content.reviewedOn
            )
        }
        guard let base = Self.scaled(mapBase), let highlight = Self.scaled(mapHighlight) else {
            return nil
        }
        return CountryDetail(
            iso2: iso2,
            m49Region: m49Region,
            m49Subregion: m49Subregion,
            stats: domainStats,
            content: domainContent,
            sources: sources,
            photo: photo.map {
                CountryPhoto(
                    url: $0.url,
                    width: $0.width,
                    height: $0.height,
                    photographerName: $0.photographerName,
                    photographerURL: $0.photographerURL,
                    sourceURL: $0.sourceURL
                )
            },
            map: CountryMap(base: base, highlight: highlight),
            attribution: DataAttribution(text: attribution.text, url: attribution.url)
        )
    }

    private static func domainStats(_ stats: Stats) -> CountryStats? {
        guard
            let primary = Religion(rawValue: stats.primaryReligion),
            let unreachedPopulation = stats.unreachedPopulation.toDomain(),
            let unreachedGroups = stats.unreachedGroups.toDomain()
        else {
            return nil
        }
        var shares: [Domain.ReligionShare] = []
        for share in stats.religions {
            guard
                let religion = Religion(rawValue: share.religion),
                let percent = ServerValueParser.decimal(share.percent)
            else {
                return nil
            }
            shares.append(Domain.ReligionShare(religion: religion, percent: percent))
        }
        return CountryStats(
            population: stats.population,
            unreachedPopulation: unreachedPopulation,
            unreachedGroups: unreachedGroups,
            primaryReligion: primary,
            religions: shares,
            fetchedAt: stats.fetchedAt
        )
    }

    private static func rawKeyed(_ urls: [ImageScale: URL]) -> [String: URL] {
        Dictionary(uniqueKeysWithValues: urls.map { ($0.key.rawValue, $0.value) })
    }

    private static func scaled(_ urls: [String: URL]) -> [ImageScale: URL]? {
        var result: [ImageScale: URL] = [:]
        for (key, url) in urls {
            guard let scale = ImageScale(rawValue: key) else {
                return nil
            }
            result[scale] = url
        }
        return result
    }
}
