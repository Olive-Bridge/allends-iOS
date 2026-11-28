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
        #expect(RegionLine.text(subregion: "Eastern Asia", continent: .asia) == "동아시아 · 아시아")
    }

    @Test("하위 지역이 비어 있으면 대륙만 쓴다")
    func text_하위지역없음_대륙만() {
        #expect(RegionLine.text(subregion: "", continent: .asia) == "아시아")
    }

    @Test("대륙을 모르면 하위 지역만 쓴다")
    func text_대륙없음_하위지역만() {
        #expect(RegionLine.text(subregion: "Eastern Asia", continent: nil) == "동아시아")
    }

    @Test("모르는 하위 지역 이름은 받은 그대로 쓴다")
    func text_모르는하위지역_그대로() {
        #expect(RegionLine.text(subregion: "Atlantis", continent: nil) == "Atlantis")
    }
}
