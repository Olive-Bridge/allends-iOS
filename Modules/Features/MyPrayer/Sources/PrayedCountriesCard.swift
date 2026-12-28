//
//  PrayedCountriesCard.swift
//  MyPrayer
//

import DesignSystem
import Domain
import SwiftUI

/// 기도한 나라 비율 카드. '자세히'로 목록을 연다.
struct PrayedCountriesCard: View {
    let summary: PrayerSummary
    let onShowDetail: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.spacing) {
            HStack {
                Text(String(localized: "기도한 나라", bundle: .localizedModule))
                    .appText(\.caption, color: \.textSecondary)
                Spacer()
                CardDetailButton(
                    title: String(localized: "자세히", bundle: .localizedModule),
                    action: onShowDetail
                )
            }
            HStack(alignment: .firstTextBaseline, spacing: theme.spacing(\.sm)) {
                Text(PrayerFormat.prayedPercent(summary))
                    .appText(\.figureLarge, color: \.accent)
                Text(PrayerFormat.prayedFraction(summary))
                    .appText(\.bodySmall, color: \.textSecondary)
            }
            .accessibilityElement(children: .combine)
            ProgressView(value: summary.prayedCountryFraction)
                .progressViewStyle(PrayedProgressStyle())
        }
        .padding(.vertical, Layout.verticalPadding)
        .padding(.horizontal, theme.spacing(\.lg))
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
    }
}

private enum Layout {
    static let spacing: CGFloat = 10
    static let verticalPadding: CGFloat = 18
    static let cornerRadius: CGFloat = 14
}

#if DEBUG
    #Preview {
        PrayedCountriesCard(summary: .sample) {}
            .appPreview()
    }
#endif
