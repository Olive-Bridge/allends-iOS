//
//  ResponseFixtures.swift
//  DataTests
//

import Foundation
import Networking

/// 생성 응답 타입의 정상 값. 테스트는 필요한 필드만 바꿔 쓴다.
/// Data 테스트끼리만 쓰므로 Testing 모듈로 빼지 않는다.
enum ResponseFixtures {
    static let fetchedAt = Date(timeIntervalSince1970: Value.fetchedAtSeconds)

    static func today(date: String = "2026-11-28", iso2: String = "KR") -> Components.Schemas.TodayResponse {
        .init(date: date, iso2: iso2, cycleNo: 1, isOverride: false)
    }

    static func partOfTotal(pct: String = "12.5") -> Components.Schemas.PartOfTotal {
        .init(part: Value.part, total: Value.total, pct: pct)
    }

    static func stats(
        religionPct: String = "30.25",
        primaryReligion: Components.Schemas.Religion = .christianity
    ) -> Components.Schemas.StatsOut {
        .init(
            population: Value.population,
            unreachedPopulation: partOfTotal(),
            unreachedGroups: partOfTotal(),
            primaryReligion: primaryReligion,
            religions: [.init(key: .christianity, pct: religionPct)],
            fetchedAt: fetchedAt
        )
    }

    static func content(lang: String = "ko", reviewedOn: String? = "2026-11-20") -> Components.Schemas.ContentOut {
        .init(lang: lang, body: "본문", prayers: ["기도"], writtenOn: "2026-11-01", reviewedOn: reviewedOn)
    }

    static func photo() -> Components.Schemas.PhotoOut {
        .init(
            url: "https://cdn.example.com/photos/KR.jpg",
            width: Value.photoWidth,
            height: Value.photoHeight,
            photographerName: "작가",
            photographerUrl: "https://unsplash.com/@a",
            sourceUrl: "https://unsplash.com/photos/b"
        )
    }

    static func map(baseKeys: [String: String] = [
        "2x": "https://cdn.example.com/maps/KR_base@2x.png",
        "3x": "https://cdn.example.com/maps/KR_base@3x.png",
    ]) -> Components.Schemas.MapOut {
        .init(
            base: .init(additionalProperties: baseKeys),
            highlight: .init(additionalProperties: ["2x": "https://cdn.example.com/maps/KR_highlight@2x.png"])
        )
    }

    static func detail(
        iso2: String = "KR",
        stats: Components.Schemas.StatsOut? = stats(),
        content: Components.Schemas.ContentOut? = content(),
        photo: Components.Schemas.PhotoOut? = photo(),
        map: Components.Schemas.MapOut = map()
    ) -> Components.Schemas.CountryDetailResponse {
        .init(
            iso2: iso2,
            m49Region: "asia",
            m49Subregion: "eastern_asia",
            stats: stats,
            content: content,
            sources: ["출처"],
            photo: photo,
            map: map,
            attribution: .init(text: "Joshua Project", url: "https://joshuaproject.net")
        )
    }

    static func world(christianPct: String = "32.1") -> Components.Schemas.WorldResponse {
        .init(
            unreachedPopulation: partOfTotal(),
            unreachedGroups: partOfTotal(),
            languagesWithoutResources: partOfTotal(),
            christianPct: christianPct,
            fetchedAt: fetchedAt
        )
    }

    static func countryList() -> Components.Schemas.CountryListResponse {
        .init(countries: [.init(iso2: "KR", m49Region: "asia", m49Subregion: "eastern_asia")])
    }
}

private enum Value {
    static let fetchedAtSeconds: TimeInterval = 1_795_800_000
    static let part = 1
    static let total = 8
    static let population = 51_000_000
    static let photoWidth = 800
    static let photoHeight = 450
}
