//
//  PrayedCountriesTabBar.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 기도한 나라 / 아직을 오가는 2분할 세그먼트. 홈 위에 고른 칸만 흰 바탕이다.
struct PrayedCountriesTabBar: View {
    @Binding var selection: PrayedCountriesTab
    let prayedCount: Int
    let remainingCount: Int

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing(\.xs)) {
            ForEach(PrayedCountriesTab.allCases, id: \.self) { tab in
                let isSelected = tab == selection
                Button {
                    withAnimation(.app(theme.metrics.duration.fast)) { selection = tab }
                } label: {
                    Text(tab.title(count: count(for: tab)))
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(isSelected ? .bold : .medium)
                        .frame(maxWidth: .infinity, minHeight: Layout.segmentHeight)
                        .background(
                            isSelected ? theme.colors.surface : .clear,
                            in: RoundedRectangle(cornerRadius: Layout.segmentRadius, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(theme.spacing(\.xs))
        .background(
            theme.colors.controlTrack,
            in: RoundedRectangle(cornerRadius: Layout.trackRadius, style: .continuous)
        )
    }

    private func count(for tab: PrayedCountriesTab) -> Int {
        switch tab {
        case .prayed: prayedCount
        case .remaining: remainingCount
        }
    }
}

private enum Layout {
    static let segmentHeight: CGFloat = 36
    static let segmentRadius: CGFloat = 9
    static let trackRadius: CGFloat = 12
}

#Preview {
    @Previewable @State var selection = PrayedCountriesTab.prayed
    PrayedCountriesTabBar(selection: $selection, prayedCount: 42, remainingCount: 155)
        .appPreview()
}
