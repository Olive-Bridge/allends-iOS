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
                Button(action: onShowDetail) {
                    HStack(spacing: theme.spacing(\.xxs)) {
                        Text(String(localized: "자세히", bundle: .localizedModule))
                        Image(.forward)
                            .appIcon(\.xs, weight: .bold)
                            .accessibilityHidden(true)
                    }
                    .appText(\.bodySmall, color: \.accent)
                    .fontWeight(.bold)
                    .frame(minHeight: theme.metrics.minimumHitTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.vertical, -Layout.buttonOutset)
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

/// 시안의 8pt 진행 막대. 홈은 `controlTrack`, 채움은 `accent`.
private struct PrayedProgressStyle: ProgressViewStyle {
    @Environment(\.theme) private var theme

    func makeBody(configuration: Configuration) -> some View {
        GeometryReader { proxy in
            Capsule()
                .fill(theme.colors.controlTrack)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(theme.colors.accent)
                        .frame(width: proxy.size.width * (configuration.fractionCompleted ?? 0))
                }
        }
        .frame(height: Layout.barHeight)
    }
}

private enum Layout {
    static let spacing: CGFloat = 10
    static let verticalPadding: CGFloat = 18
    static let cornerRadius: CGFloat = 14
    static let barHeight: CGFloat = 8
    /// '자세히'의 터치 영역을 44pt 로 두되 카드 높이는 늘리지 않는다.
    static let buttonOutset: CGFloat = 12
}

#if DEBUG
    #Preview {
        PrayedCountriesCard(summary: .sample) {}
            .appPreview()
    }
#endif
