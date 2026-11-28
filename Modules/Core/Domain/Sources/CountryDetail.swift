//
//  CountryDetail.swift
//  Domain
//

import Foundation

/// 오늘의 나라와 국가 상세가 보여 주는 10개 항목의 데이터.
///
/// 국가명은 저장하지 않는다. 화면이 `iso2` 에서 사용자 언어로 만든다.
public struct CountryDetail: Sendable, Hashable {
    public let iso2: String
    /// 지역 이름(예: "동아시아"). 서버가 사용자 언어로 준다.
    public let regionName: String
    public let continent: Continent
    public let population: Int
    public let religions: [ReligionShare]
    public let unreachedPopulation: UnreachedStat
    public let unreachedPeoples: UnreachedStat
    public let situations: [CountrySituation]
    public let prayerTopics: [String]
    /// 한 줄 출처 표기.
    public let sources: String
    public let writtenAt: Date
    public let photoURL: URL?
    public let mapBaseURL: URL?
    public let mapHighlightURL: URL?

    public init(
        iso2: String,
        regionName: String,
        continent: Continent,
        population: Int,
        religions: [ReligionShare],
        unreachedPopulation: UnreachedStat,
        unreachedPeoples: UnreachedStat,
        situations: [CountrySituation],
        prayerTopics: [String],
        sources: String,
        writtenAt: Date,
        photoURL: URL?,
        mapBaseURL: URL?,
        mapHighlightURL: URL?
    ) {
        self.iso2 = iso2
        self.regionName = regionName
        self.continent = continent
        self.population = population
        self.religions = religions
        self.unreachedPopulation = unreachedPopulation
        self.unreachedPeoples = unreachedPeoples
        self.situations = situations
        self.prayerTopics = prayerTopics
        self.sources = sources
        self.writtenAt = writtenAt
        self.photoURL = photoURL
        self.mapBaseURL = mapBaseURL
        self.mapHighlightURL = mapHighlightURL
    }

    /// 다른 값은 그대로 두고 `iso2` 만 바꾼 사본.
    public func replacingISO2(_ iso2: String) -> CountryDetail {
        CountryDetail(
            iso2: iso2,
            regionName: regionName,
            continent: continent,
            population: population,
            religions: religions,
            unreachedPopulation: unreachedPopulation,
            unreachedPeoples: unreachedPeoples,
            situations: situations,
            prayerTopics: prayerTopics,
            sources: sources,
            writtenAt: writtenAt,
            photoURL: photoURL,
            mapBaseURL: mapBaseURL,
            mapHighlightURL: mapHighlightURL
        )
    }
}
