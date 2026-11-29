//
//  WorldSummaryCard.swift
//  World
//

import CountryProfile
import DesignSystem
import Domain
import SwiftUI

/// 강조색 바탕의 "세계 현황" 카드. 2×2 수치와 미전도 기준 i 버튼.
struct WorldSummaryCard: View {
    let stats: WorldStats
    let onShowDefinition: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
            HStack {
                Text(String(localized: "세계 현황", bundle: .localizedModule))
                    .appText(\.bodyMedium, color: \.onAccent)
                    .fontWeight(.bold)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(String(localized: "Joshua Project 기준", bundle: .localizedModule))
                    .appText(\.footnote, color: \.onAccent)
                DefinitionInfoButton(tint: \.onAccent, action: onShowDefinition)
            }
            Grid(alignment: .topLeading, horizontalSpacing: theme.spacing(\.md), verticalSpacing: theme.spacing(\.lg)) {
                GridRow {
                    stat(
                        String(localized: "미전도 인구", bundle: .localizedModule),
                        stats.unreachedPopulation.percent,
                        fraction(stats.unreachedPopulation, unit: String(localized: "명", bundle: .localizedModule))
                    )
                    stat(
                        String(localized: "미전도 종족", bundle: .localizedModule),
                        stats.unreachedGroups.percent,
                        fraction(stats.unreachedGroups, unit: String(localized: "종족", bundle: .localizedModule))
                    )
                }
                GridRow {
                    stat(
                        String(localized: "사역 자원이 없는 언어", bundle: .localizedModule),
                        stats.languagesWithoutResources.percent,
                        fraction(stats.languagesWithoutResources, unit: String(localized: "개", bundle: .localizedModule))
                    )
                    stat(String(localized: "세계 기독교인 비율", bundle: .localizedModule), stats.christianPercent, nil)
                }
            }
        }
        .padding(Layout.padding)
        .background(
            theme.colors.accentFill,
            in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
        )
    }

    private func stat(_ title: String, _ percent: Decimal, _ detail: String?) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
            // 작은 글자는 onAccentSecondary(3.9:1)가 대비 기준에 못 미쳐 onAccent 로 쓴다.
            Text(title)
                .appText(\.caption, color: \.onAccent)
            Text(ProfileNumberFormat.percent(percent))
                .appText(\.figureMedium, color: \.onAccent)
            if let detail {
                Text(detail)
                    .appText(\.caption, color: \.onAccent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func fraction(_ stat: PartOfTotal, unit: String) -> String {
        let part = ProfileNumberFormat.count(stat.part)
        let total = ProfileNumberFormat.count(stat.total)
        return String(localized: "\(part) / \(total) \(unit)", bundle: .localizedModule)
    }
}

private enum Layout {
    static let padding: CGFloat = 20
    static let cornerRadius: CGFloat = 18
}

#if DEBUG
    #Preview {
        WorldSummaryCard(stats: .sample) {}
            .appPreview()
    }
#endif
