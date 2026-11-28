//
//  CountrySourceFooter.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 출처, 작성일, Joshua Project 표기.
struct CountrySourceFooter: View {
    let sources: String
    let writtenAt: Date

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(String(localized: "출처: \(sources) · 작성일 \(writtenAt.formatted(date: .numeric, time: .omitted))", bundle: .module))
            Text(attribution)
        }
        .appText(\.footnote, color: \.textSecondary)
        .tint(theme.colors.accent)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var attribution: AttributedString {
        JoshuaProjectAttribution.text(suffix: String(localized: " · 모든 수치는 추정치입니다", bundle: .module))
    }
}

#Preview {
    CountrySourceFooter(sources: CountryDetail.sample.sources, writtenAt: CountryDetail.sample.writtenAt)
        .appPreview()
}
