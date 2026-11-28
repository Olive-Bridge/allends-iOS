//
//  CountrySituationSection.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// "나라 상황". 꼭지마다 굵은 소제목과 본문 문단.
struct CountrySituationSection: View {
    let situations: [CountrySituation]

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
            Text(String(localized: "나라 상황", bundle: .module))
                .appText(\.titleMedium, color: \.textPrimary)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(situations.enumerated()), id: \.offset) { _, situation in
                VStack(alignment: .leading, spacing: theme.spacing(\.xs)) {
                    Text(situation.title)
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(.bold)
                    ForEach(Array(situation.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph)
                            .appText(\.bodyMedium, color: \.textPrimary)
                            .lineSpacing(Layout.paragraphLineSpacing)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private enum Layout {
    /// 시안의 행간 1.7 에 맞춘다(본문 토큰 1.5 위에 더한다).
    static let paragraphLineSpacing: CGFloat = 3
}

#Preview {
    CountrySituationSection(situations: CountryDetail.sample.situations)
        .appPreview()
}
