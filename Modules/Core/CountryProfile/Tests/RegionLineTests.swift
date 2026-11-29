//
//  RegionLineTests.swift
//  CountryProfileTests
//

@testable import CountryProfile
import Domain
import Testing

@Suite("RegionLine")
struct RegionLineTests {
    @Test("하위 지역과 대륙이 모두 있으면 '하위 지역 · 대륙'이다")
    func text_둘다있음_가운뎃점() {
        #expect(RegionLine.text(subregion: "eastern_asia", continent: .asia) == "동아시아 · 아시아")
    }

    @Test("하위 지역이 비어 있으면 대륙만 쓴다")
    func text_하위지역없음_대륙만() {
        #expect(RegionLine.text(subregion: "", continent: .asia) == "아시아")
    }

    @Test("대륙을 모르면 하위 지역만 쓴다")
    func text_대륙없음_하위지역만() {
        #expect(RegionLine.text(subregion: "eastern_asia", continent: nil) == "동아시아")
    }

    /// 서버 시드(app/seed/countries.json)의 하위 지역 키 22개. 서버 값이 바뀌면 함께 바꾼다.
    @Test("서버가 보내는 하위 지역 키는 모두 화면 문구로 바뀐다", arguments: [
        "northern_africa", "eastern_africa", "middle_africa", "southern_africa", "western_africa",
        "caribbean", "central_america", "south_america", "northern_america",
        "central_asia", "eastern_asia", "south_eastern_asia", "southern_asia", "western_asia",
        "eastern_europe", "northern_europe", "southern_europe", "western_europe",
        "australia_and_new_zealand", "melanesia", "micronesia", "polynesia",
    ])
    func display_서버하위지역키_문구로바뀜(key: String) {
        #expect(M49SubregionName.display(key) != key)
    }

    @Test("모르는 하위 지역 이름은 받은 그대로 쓴다")
    func text_모르는하위지역_그대로() {
        #expect(RegionLine.text(subregion: "Atlantis", continent: nil) == "Atlantis")
    }
}
