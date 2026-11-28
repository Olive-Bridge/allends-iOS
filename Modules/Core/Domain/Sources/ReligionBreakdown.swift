//
//  ReligionBreakdown.swift
//  Domain
//

/// 기획서 "종교 비율" 표시 규칙으로 묶은 결과.
///
/// - 기독교는 항상 맨 앞이고 0% 여도 들어간다.
/// - 그다음 기독교·기타·미상을 뺀 가장 큰 종교 2개를 비율 순으로 둔다.
/// - 나머지 종교와 기타·미상은 맨 뒤 기타 한 칸으로 합친다. 합이 0 이면 기타 칸은 없다.
/// - 주요 종교는 묶기 전 가장 큰 종교다.
public struct ReligionBreakdown: Sendable, Hashable {
    /// 화면에 보일 칸. 최대 4개.
    public let segments: [ReligionShare]
    /// 묶기 전 가장 큰 종교. 입력이 비어 있으면 미상이다.
    public let primary: Religion

    public init(shares: [ReligionShare]) {
        primary = Self.largest(in: shares) ?? .unknown

        let christianity = shares
            .filter { $0.religion == .christianity }
            .reduce(0) { $0 + $1.percent }
        let ranked = Self.ranked(shares.filter { !Self.excludedFromRanking.contains($0.religion) })
        let top = Array(ranked.prefix(Self.rankedSlotCount))
        let remainder = ranked.dropFirst(Self.rankedSlotCount).reduce(0) { $0 + $1.percent }
            + shares.filter { Self.mergedIntoOther.contains($0.religion) }.reduce(0) { $0 + $1.percent }

        var segments = [ReligionShare(religion: .christianity, percent: christianity)]
        segments.append(contentsOf: top)
        if remainder > 0 {
            segments.append(ReligionShare(religion: .other, percent: remainder))
        }
        self.segments = segments
    }

    /// 기독교 다음에 보일 큰 종교 칸 수.
    private static let rankedSlotCount = 2
    /// 기타로 합치는 종교.
    private static let mergedIntoOther: Set<Religion> = [.other, .unknown]
    /// 큰 종교를 고를 때 빼는 종교.
    private static let excludedFromRanking: Set<Religion> = mergedIntoOther.union([.christianity])

    /// 비율 내림차순. 같으면 `Religion.allCases` 순서로 고정한다.
    private static func ranked(_ shares: [ReligionShare]) -> [ReligionShare] {
        shares.sorted { lhs, rhs in
            if lhs.percent != rhs.percent {
                return lhs.percent > rhs.percent
            }
            return order(of: lhs.religion) < order(of: rhs.religion)
        }
    }

    private static func largest(in shares: [ReligionShare]) -> Religion? {
        ranked(shares).first?.religion
    }

    private static func order(of religion: Religion) -> Int {
        Religion.allCases.firstIndex(of: religion) ?? Religion.allCases.count
    }
}
