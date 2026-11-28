//
//  PrayerStatCard.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 작은 흰 카드 하나. 라벨과 굵은 값("총 42일").
struct PrayerStatCard: View {
    let title: String
    let value: String

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xs)) {
            Text(title)
                .appText(\.caption, color: \.textSecondary)
            Text(value)
                .appText(\.figureMedium, color: \.textPrimary)
        }
        .padding(theme.spacing(\.lg))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
}

#Preview {
    PrayerStatCard(title: "기도한 날", value: "총 42일")
        .appPreview()
}
