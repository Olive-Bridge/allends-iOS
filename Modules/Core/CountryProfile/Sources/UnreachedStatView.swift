//
//  UnreachedStatView.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 미전도 수치 한 칸. 라벨, 큰 %, 작은 "부분 / 전체 단위".
struct UnreachedStatView: View {
    let title: String
    let stat: PartOfTotal
    /// "명", "종족" 같은 단위.
    let unit: String

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
            Text(title)
                .appText(\.caption, color: \.textSecondary)
            Text(ProfileNumberFormat.percent(stat.percent))
                .appText(\.figureLarge, color: \.accent)
            Text(fraction)
                .appText(\.caption, color: \.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var fraction: String {
        let part = ProfileNumberFormat.count(stat.part)
        let total = ProfileNumberFormat.count(stat.total)
        return String(localized: "\(part) / \(total) \(unit)", bundle: .localizedModule)
    }
}

#Preview {
    UnreachedStatView(
        title: "미전도 인구",
        stat: PartOfTotal(part: 487_000, total: 51_530_000, percent: 1),
        unit: "명"
    )
    .appPreview()
}
