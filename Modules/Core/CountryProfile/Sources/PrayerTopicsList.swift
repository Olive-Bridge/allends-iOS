//
//  PrayerTopicsList.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// "기도제목". 흰 카드 안 번호 목록.
struct PrayerTopicsList: View {
    let topics: [String]
    /// 기도제목이 실제로 쓰인 언어.
    let language: AppLanguage

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
            Text(String(localized: "기도제목", bundle: .localizedModule))
                .appText(\.titleMedium, color: \.textPrimary)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(Array(topics.enumerated()), id: \.offset) { index, topic in
                    if index > 0 {
                        theme.colors.separator.frame(height: Layout.dividerHeight)
                    }
                    row(number: index + 1, topic: topic)
                }
            }
            .background(
                theme.colors.surface,
                in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
            )
        }
    }

    private func row(number: Int, topic: String) -> some View {
        HStack(alignment: .top, spacing: theme.spacing(\.md)) {
            Text(number.formatted())
                .appText(\.bodySmall, color: \.prayerNumber)
                .fontWeight(.bold)
                .frame(width: Layout.numberSize, height: Layout.numberSize)
                .background(theme.colors.prayerNumberBackground, in: Circle())
            Text(CountryBodyText.attributed(topic, language: language, accent: theme.colors.accent))
                .appText(\.bodyMedium, color: \.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Layout.rowVerticalPadding)
        .padding(.horizontal, theme.spacing(\.lg))
        .accessibilityElement(children: .combine)
    }
}

private enum Layout {
    static let numberSize: CGFloat = 24
    static let cornerRadius: CGFloat = 14
    static let rowVerticalPadding: CGFloat = 14
    static let dividerHeight: CGFloat = 1
}

#Preview {
    PrayerTopicsList(topics: ["첫째 기도제목", "둘째 기도제목"], language: .korean)
        .appPreview()
}
