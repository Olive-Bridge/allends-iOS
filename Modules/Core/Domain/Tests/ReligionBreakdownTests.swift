//
//  ReligionBreakdownTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("ReligionBreakdown")
struct ReligionBreakdownTests {
    /// 시안 `Religion` 대지 예시 1.
    private let example1 = [
        ReligionShare(religion: .islam, percent: 96),
        ReligionShare(religion: .christianity, percent: 2),
        ReligionShare(religion: .nonReligious, percent: 1.2),
        ReligionShare(religion: .other, percent: 0.6),
        ReligionShare(religion: .unknown, percent: 0.2),
    ]

    /// 시안 `Religion` 대지 예시 2.
    private let example2 = [
        ReligionShare(religion: .buddhism, percent: 38),
        ReligionShare(religion: .christianity, percent: 30),
        ReligionShare(religion: .nonReligious, percent: 22),
        ReligionShare(religion: .ethnic, percent: 7),
        ReligionShare(religion: .islam, percent: 2),
        ReligionShare(religion: .other, percent: 1),
    ]

    /// 시안 `Religion` 대지 예시 3.
    private let example3 = [
        ReligionShare(religion: .hinduism, percent: 52),
        ReligionShare(religion: .ethnic, percent: 18),
        ReligionShare(religion: .islam, percent: 14),
        ReligionShare(religion: .christianity, percent: 9),
        ReligionShare(religion: .buddhism, percent: 4),
        ReligionShare(religion: .nonReligious, percent: 2),
        ReligionShare(religion: .other, percent: 0.7),
        ReligionShare(religion: .unknown, percent: 0.3),
    ]

    @Test("기독교가 0% 여도 맨 앞에 0으로 들어간다")
    func segments_기독교0퍼센트_맨앞에0으로포함() throws {
        let breakdown = ReligionBreakdown(shares: [
            ReligionShare(religion: .islam, percent: 99),
            ReligionShare(religion: .other, percent: 1),
        ])

        let first = try #require(breakdown.segments.first)
        #expect(first.religion == .christianity)
        #expect(first.percent == 0)
    }

    @Test("큰 종교가 3개 이상이면 상위 2개만 비율 순으로 두고 나머지는 기타로 합친다")
    func segments_큰종교3개이상_상위2개만비율순() {
        let breakdown = ReligionBreakdown(shares: example2)

        #expect(breakdown.segments.map(\.religion) == [.christianity, .buddhism, .nonReligious, .other])
        #expect(breakdown.segments.map(\.percent).prefix(3) == [30, 38, 22])
        #expect(isClose(breakdown.segments.last?.percent, 10))
    }

    @Test("기타와 미상은 상위 선정에서 빠지고 기타에 합산된다")
    func segments_기타와미상_상위선정에서빠지고기타에합산() {
        let breakdown = ReligionBreakdown(shares: example1)

        #expect(breakdown.segments.map(\.religion) == [.christianity, .islam, .nonReligious, .other])
        #expect(isClose(breakdown.segments.last?.percent, 0.8))
    }

    @Test("예시 3은 힌두교·민족 종교가 상위 2개이고 나머지가 기타로 합쳐진다")
    func segments_예시3_힌두민족상위_나머지기타() {
        let breakdown = ReligionBreakdown(shares: example3)

        #expect(breakdown.segments.map(\.religion) == [.christianity, .hinduism, .ethnic, .other])
        #expect(isClose(breakdown.segments.last?.percent, 21))
    }

    @Test("남는 종교가 없으면 기타 칸이 없다")
    func segments_남는종교없음_기타칸없음() {
        let breakdown = ReligionBreakdown(shares: [
            ReligionShare(religion: .christianity, percent: 60),
            ReligionShare(religion: .nonReligious, percent: 40),
        ])

        #expect(breakdown.segments.map(\.religion) == [.christianity, .nonReligious])
    }

    @Test("주요 종교는 기타로 묶이기 전 가장 큰 종교다")
    func primary_기타로묶이기전_가장큰종교() {
        #expect(ReligionBreakdown(shares: example1).primary == .islam)
        #expect(ReligionBreakdown(shares: example2).primary == .buddhism)
        #expect(ReligionBreakdown(shares: example3).primary == .hinduism)
        #expect(ReligionBreakdown(shares: CountryDetail.sample.religions).primary == .nonReligious)
    }

    private func isClose(_ value: Double?, _ expected: Double) -> Bool {
        guard let value else { return false }
        return abs(value - expected) < tolerance
    }

    private let tolerance = 0.000_1
}
