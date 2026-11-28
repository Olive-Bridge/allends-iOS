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
    let summary: WorldSummary
    let onShowDefinition: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
            HStack {
                Text(String(localized: "세계 현황", bundle: .module))
                    .appText(\.bodyMedium, color: \.onAccent)
                    .fontWeight(.bold)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(String(localized: "Joshua Project 기준", bundle: .module))
                    .appText(\.footnote, color: \.onAccent)
                DefinitionInfoButton(tint: \.onAccent, action: onShowDefinition)
            }
            Grid(alignment: .topLeading, horizontalSpacing: theme.spacing(\.md), verticalSpacing: theme.spacing(\.lg)) {
                GridRow {
                    stat(
                        String(localized: "미전도 인구", bundle: .module),
                        summary.unreachedPopulation.percent,
                        fraction(summary.unreachedPopulation, unit: String(localized: "명", bundle: .module))
                    )
                    stat(
                        String(localized: "미전도 종족", bundle: .module),
                        summary.unreachedPeoples.percent,
                        fraction(summary.unreachedPeoples, unit: String(localized: "종족", bundle: .module))
                    )
                }
                GridRow {
                    stat(
                        String(localized: "사역 자원이 없는 언어", bundle: .module),
                        summary.languagesWithoutResources.percent,
                        fraction(summary.languagesWithoutResources, unit: String(localized: "개", bundle: .module))
                    )
                    stat(String(localized: "세계 기독교인 비율", bundle: .module), summary.christianPercent, nil)
                }
            }
        }
        .padding(Layout.padding)
        .background(
            theme.colors.accentFill,
            in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
        )
    }

    private func stat(_ title: String, _ percent: Double, _ detail: String?) -> some View {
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

    private func fraction(_ stat: UnreachedStat, unit: String) -> String {
        let part = ProfileNumberFormat.count(stat.part)
        let total = ProfileNumberFormat.count(stat.total)
        return String(localized: "\(part) / \(total) \(unit)", bundle: .module)
    }
}

private enum Layout {
    static let padding: CGFloat = 20
    static let cornerRadius: CGFloat = 18
}

#Preview {
    WorldSummaryCard(summary: .sample) {}
        .appPreview()
}
