//
//  CountryDetailMappingTests.swift
//  DataTests
//

@testable import Data
import Domain
import Foundation
import Networking
import Testing

@Suite("나라 상세 매핑")
struct CountryDetailMappingTests {
    @Test("정상 응답은 비율을 Decimal 로 바꾼다")
    func toDomain_ok_parsesPercent() throws {
        let detail = try ResponseFixtures.detail().toDomain()

        let expected = Decimal(string: "30.25", locale: Locale(identifier: "en_US_POSIX"))

        #expect(detail.stats?.religions.first?.percent == expected)
    }

    @Test("정상 응답의 본문 언어는 응답의 content.lang 이다")
    func toDomain_ok_usesContentLanguage() throws {
        let detail = try ResponseFixtures.detail(content: ResponseFixtures.content(lang: "en")).toDomain()

        #expect(detail.content?.language == .english)
    }

    @Test("종교 비율을 해석하지 못하면 invalidData")
    func toDomain_badReligionPercent_throwsInvalidData() {
        let response = ResponseFixtures.detail(stats: ResponseFixtures.stats(religionPct: "3e1"))

        #expect(throws: CountryError.invalidData) {
            try response.toDomain()
        }
    }

    @Test("stats·content·photo 가 없으면 nil 로 둔다")
    func toDomain_nullables_mapsToNil() throws {
        let detail = try ResponseFixtures.detail(stats: nil, content: nil, photo: nil).toDomain()

        #expect(detail.stats == nil)
        #expect(detail.content == nil)
        #expect(detail.photo == nil)
    }

    @Test("unknown 종교도 그대로 옮긴다")
    func toDomain_unknownReligion_mapsToUnknown() throws {
        let detail = try ResponseFixtures.detail(stats: ResponseFixtures.stats(primaryReligion: .unknown)).toDomain()

        #expect(detail.stats?.primaryReligion == .unknown)
    }

    @Test("모르는 지도 배율 키는 무시한다")
    func toDomain_unknownMapKey_isIgnored() throws {
        let map = ResponseFixtures.map(baseKeys: [
            "2x": "https://cdn.example.com/maps/KR_base@2x.png",
            "4x": "https://cdn.example.com/maps/KR_base@4x.png",
        ])

        let detail = try ResponseFixtures.detail(map: map).toDomain()

        #expect(Set(detail.map.base.keys) == [.x2])
    }

    @Test("아는 배율의 주소를 해석하지 못하면 invalidData")
    func toDomain_badMapURL_throwsInvalidData() {
        let response = ResponseFixtures.detail(map: ResponseFixtures.map(baseKeys: ["2x": "maps/KR.png"]))

        #expect(throws: CountryError.invalidData) {
            try response.toDomain()
        }
    }

    @Test("7개 밖의 본문 언어는 invalidData")
    func toDomain_unsupportedContentLanguage_throwsInvalidData() {
        let response = ResponseFixtures.detail(content: ResponseFixtures.content(lang: "de"))

        #expect(throws: CountryError.invalidData) {
            try response.toDomain()
        }
    }

    @Test("검토일이 없으면 nil")
    func toDomain_noReviewedOn_mapsToNil() throws {
        let detail = try ResponseFixtures.detail(content: ResponseFixtures.content(reviewedOn: nil)).toDomain()

        #expect(detail.content?.reviewedOn == nil)
    }

    @Test("모든 서버 종교 구분이 같은 이름의 도메인 값이 된다", arguments: Components.Schemas.Religion.allCases)
    func religion_mapsByName(religion: Components.Schemas.Religion) {
        #expect(religion.domain.rawValue == religion.rawValue)
    }
}
