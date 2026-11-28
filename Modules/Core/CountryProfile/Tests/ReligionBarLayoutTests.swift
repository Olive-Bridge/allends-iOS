//
//  ReligionBarLayoutTests.swift
//  CountryProfileTests
//

import CoreGraphics
@testable import CountryProfile
import Testing

@Suite("ReligionBarLayout")
struct ReligionBarLayoutTests {
    private let gap: CGFloat = 2
    private let minimum: CGFloat = 3

    @Test("기독교 0% 칸도 최소 폭을 받고 전체 폭을 넘지 않는다")
    func widths_0퍼센트칸_최소폭() {
        let widths = ReligionBarLayout.widths(percents: [0, 99, 1], total: 302, gap: gap, minimum: minimum)

        #expect(widths[0] == minimum)
        #expect(widths[2] == minimum)
        #expect(abs(widths.reduce(0, +) - 298) < 0.001)
    }

    @Test("한 종교가 대부분이면 나머지는 최소 폭이고 큰 칸이 남은 폭을 가진다")
    func widths_예시1_큰칸이나머지() {
        // 예시 1을 묶은 결과: 기독교 2, 이슬람 96, 무종교 1.2, 기타 0.8
        let widths = ReligionBarLayout.widths(percents: [2, 96, 1.2, 0.8], total: 206, gap: gap, minimum: minimum)

        #expect(widths[2] == minimum)
        #expect(widths[3] == minimum)
        #expect(widths[1] > widths[0])
        #expect(abs(widths.reduce(0, +) - 200) < 0.001)
    }

    @Test("비율 합이 0 이면 균등하게 나눈다")
    func widths_합0_균등() {
        let widths = ReligionBarLayout.widths(percents: [0, 0], total: 102, gap: gap, minimum: minimum)

        #expect(widths == [50, 50])
    }

    @Test("칸이 없으면 빈 배열이다")
    func widths_빈입력_빈배열() {
        #expect(ReligionBarLayout.widths(percents: [], total: 100, gap: gap, minimum: minimum).isEmpty)
    }
}
