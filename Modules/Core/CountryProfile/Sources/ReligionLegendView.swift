//
//  ReligionLegendView.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 종교 비율 막대 아래 2열 범례. 막대가 접근성 라벨을 맡으므로 범례는 숨긴다.
struct ReligionLegendView: View {
    let segments: [ReligionShare]

    @Environment(\.theme) private var theme

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: theme.spacing(\.lg)), GridItem(.flexible())],
            alignment: .leading,
            spacing: Layout.rowSpacing
        ) {
            ForEach(segments, id: \.religion) { segment in
                HStack(spacing: theme.spacing(\.sm)) {
                    RoundedRectangle(cornerRadius: Layout.swatchRadius, style: .continuous)
                        .fill(theme.colors[keyPath: segment.religion.colorToken])
                        .frame(width: Layout.swatchSize, height: Layout.swatchSize)
                    Text(segment.religion.displayName)
                        .appText(\.bodySmall, color: \.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(ProfileNumberFormat.percent(segment.percent))
                        .appText(\.bodySmall, color: \.textPrimary)
                        .fontWeight(.bold)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private enum Layout {
    static let rowSpacing: CGFloat = 10
    static let swatchSize: CGFloat = 10
    static let swatchRadius: CGFloat = 3
}

#if DEBUG
    #Preview {
        ReligionLegendView(segments: ReligionBreakdown(shares: CountryDetail.sample.stats?.religions ?? []).segments)
            .appPreview()
    }
#endif
