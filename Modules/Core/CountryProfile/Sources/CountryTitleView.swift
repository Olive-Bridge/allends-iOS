//
//  CountryTitleView.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 국기 + 국가명, 그 아래 "지역 · 대륙".
struct CountryTitleView: View {
    let detail: CountryDetail

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
            HStack(spacing: theme.spacing(\.sm)) {
                if let flag = CountryFlag.emoji(iso2: detail.iso2) {
                    Text(flag)
                        .font(.largeTitle)
                        .accessibilityHidden(true)
                }
                Text(detail.displayName(locale: locale))
                    .appText(\.titleLarge, color: \.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(regionText)
                .appText(\.bodySmall, color: \.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var regionText: String {
        RegionLine.text(subregion: detail.m49Subregion, continent: detail.continent)
    }
}

#if DEBUG
    #Preview {
        CountryTitleView(detail: .sample)
            .appPreview()
    }
#endif
