//
//  MapImageURLTests.swift
//  CountryProfileTests
//

@testable import CountryProfile
import Domain
import Foundation
import Testing

@Suite("MapImageURL")
struct MapImageURLTests {
    private let twoX = URL(fileURLWithPath: "/map@2x.png")
    private let threeX = URL(fileURLWithPath: "/map@3x.png")

    @Test("3배 화면은 3x 를 쓴다")
    func preferred_3배율_3x() {
        #expect(MapImageURL.preferred([.x2: twoX, .x3: threeX], scale: 3) == threeX)
    }

    @Test("2배 화면은 2x 를 쓴다")
    func preferred_2배율_2x() {
        #expect(MapImageURL.preferred([.x2: twoX, .x3: threeX], scale: 2) == twoX)
    }

    @Test("한 배율만 있으면 그것으로 대신한다")
    func preferred_한배율만_대신() {
        #expect(MapImageURL.preferred([.x3: threeX], scale: 2) == threeX)
        #expect(MapImageURL.preferred([.x2: twoX], scale: 3) == twoX)
    }

    @Test("주소가 없으면 nil 이다")
    func preferred_없음_nil() {
        #expect(MapImageURL.preferred([:], scale: 3) == nil)
    }
}
