//
//  ReligionBarView.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 종교 비율 가로 막대. 칸 사이는 띄우고, 아주 작은 값도 최소 폭을 준다.
struct ReligionBarView: View {
    let segments: [ReligionShare]

    @Environment(\.theme) private var theme

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: Layout.gap) {
                let widths = ReligionBarLayout.widths(
                    percents: segments.map { NSDecimalNumber(decimal: $0.percent).doubleValue },
                    total: proxy.size.width,
                    gap: Layout.gap,
                    minimum: Layout.minimumWidth
                )
                ForEach(Array(zip(segments, widths)), id: \.0.religion) { segment, width in
                    theme.colors[keyPath: segment.religion.colorToken]
                        .frame(width: width)
                }
            }
        }
        .frame(height: Layout.height)
        .clipShape(Capsule(style: .continuous))
        .accessibilityElement()
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        segments
            .map { "\($0.religion.displayName) \(ProfileNumberFormat.percent($0.percent))" }
            .joined(separator: ", ")
    }
}

private enum Layout {
    static let height: CGFloat = 14
    static let gap: CGFloat = 2
    static let minimumWidth: CGFloat = 3
}

#if DEBUG
    #Preview {
        ReligionBarView(segments: ReligionBreakdown(shares: CountryDetail.sample.stats?.religions ?? []).segments)
            .appPreview()
    }
#endif
