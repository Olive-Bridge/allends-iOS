//
//  CountryInfoCard.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 지도·인구·주요 종교, 종교 비율, 미전도 현황을 담은 흰 카드.
struct CountryInfoCard: View {
    let stats: CountryStats
    let mapBaseURL: URL?
    let mapHighlightURL: URL?
    let onShowDefinition: () -> Void

    @Environment(\.theme) private var theme

    private var breakdown: ReligionBreakdown {
        ReligionBreakdown(shares: stats.religions)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
            overview
            divider
            religionSection
            divider
            unreachedSection
        }
        .padding(Layout.padding)
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
    }

    private var overview: some View {
        HStack(spacing: Layout.sectionSpacing) {
            CountryMapView(baseURL: mapBaseURL, highlightURL: mapHighlightURL)
                .frame(width: Layout.mapWidth)
            VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                fact(
                    value: String(localized: "\(ProfileNumberFormat.count(stats.population)) 명", bundle: .localizedModule),
                    label: String(localized: "인구", bundle: .localizedModule)
                )
                fact(
                    value: stats.primaryReligion.displayName,
                    label: String(localized: "주요 종교", bundle: .localizedModule)
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func fact(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .appText(\.figureSmall, color: \.textPrimary)
            Text(label)
                .appText(\.footnote, color: \.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var religionSection: some View {
        VStack(alignment: .leading, spacing: Layout.innerSpacing) {
            sectionTitle(String(localized: "종교 비율", bundle: .localizedModule))
            ReligionBarView(segments: breakdown.segments)
            ReligionLegendView(segments: breakdown.segments)
        }
    }

    private var unreachedSection: some View {
        VStack(alignment: .leading, spacing: Layout.innerSpacing) {
            HStack {
                sectionTitle(String(localized: "미전도 현황", bundle: .localizedModule))
                Spacer()
                DefinitionInfoButton(tint: \.textTertiary, action: onShowDefinition)
            }
            HStack(alignment: .top, spacing: theme.spacing(\.md)) {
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
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .appText(\.bodySmall, color: \.textPrimary)
            .fontWeight(.bold)
            .accessibilityAddTraits(.isHeader)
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
    static let mapWidth: CGFloat = 141
    static let dividerHeight: CGFloat = 1
}

#if DEBUG
    #Preview {
        if let stats = CountryDetail.sample.stats {
            CountryInfoCard(stats: stats, mapBaseURL: nil, mapHighlightURL: nil) {}
                .appPreview()
        }
    }
#endif
