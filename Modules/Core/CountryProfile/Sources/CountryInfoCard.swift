//
//  CountryInfoCard.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 인구·주요 종교·미전도 인구·미전도 종족을 2열로 놓고, 그 아래 종교 비율을 담은 흰 카드.
struct CountryInfoCard: View {
    let stats: CountryStats
    let onShowDefinition: () -> Void

    @Environment(\.theme) private var theme

    private var breakdown: ReligionBreakdown {
        ReligionBreakdown(shares: stats.religions)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
            factGrid
            divider
            religionSection
        }
        .padding(Layout.padding)
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
    }

    private var factGrid: some View {
        Grid(
            alignment: .topLeading,
            horizontalSpacing: Layout.columnSpacing,
            verticalSpacing: Layout.rowSpacing
        ) {
            GridRow {
                fact(
                    label: String(localized: "인구", bundle: .localizedModule),
                    value: String(localized: "\(ProfileNumberFormat.count(stats.population)) 명", bundle: .localizedModule)
                )
                fact(
                    label: String(localized: "주요 종교", bundle: .localizedModule),
                    value: stats.primaryReligion.displayName
                )
            }
            GridRow {
                UnreachedStatView(
                    title: String(localized: "미전도 인구", bundle: .localizedModule),
                    stat: stats.unreachedPopulation,
                    unit: String(localized: "명", bundle: .localizedModule)
                )
                UnreachedStatView(
                    title: String(localized: "미전도 종족", bundle: .localizedModule),
                    stat: stats.unreachedGroups,
                    unit: String(localized: "종족", bundle: .localizedModule)
                )
                .overlay(alignment: .topTrailing) {
                    DefinitionInfoButton(tint: \.textTertiary, action: onShowDefinition)
                }
            }
        }
    }

    /// 라벨 위, 값 아래. 미전도 칸(`UnreachedStatView`)과 같은 순서로 맞춘다.
    private func fact(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
            Text(label)
                .appText(\.caption, color: \.textSecondary)
            Text(value)
                .appText(\.figureSmall, color: \.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var religionSection: some View {
        VStack(alignment: .leading, spacing: Layout.innerSpacing) {
            ReligionBarView(segments: breakdown.segments)
            ReligionLegendView(segments: breakdown.segments)
        }
    }

    private var divider: some View {
        theme.colors.separator
            .frame(height: Layout.dividerHeight)
    }
}

private enum Layout {
    static let padding: CGFloat = 14
    static let cornerRadius: CGFloat = 18
    static let sectionSpacing: CGFloat = 14
    static let innerSpacing: CGFloat = 10
    static let columnSpacing: CGFloat = 16
    static let rowSpacing: CGFloat = 14
    static let dividerHeight: CGFloat = 1
}

#if DEBUG
    #Preview {
        if let stats = CountryDetail.sample.stats {
            CountryInfoCard(stats: stats) {}
                .appPreview()
        }
    }
#endif
