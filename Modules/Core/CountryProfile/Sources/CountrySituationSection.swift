//
//  CountrySituationSection.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// "나라 상황". 서버 본문을 그대로 보이고, 굵은 글자(문단 제목)와 강조색만 살린다.
struct CountrySituationSection: View {
    /// `<b>`, `<br>`, `<span class="accent">` 가 섞인 본문.
    let markup: String
    /// 본문이 실제로 쓰인 언어.
    let language: AppLanguage

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
            Text(String(localized: "나라 상황", bundle: .localizedModule))
                .appText(\.titleMedium, color: \.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(CountryBodyText.attributed(markup, language: language, accent: theme.colors.accent))
                .appText(\.bodyReading, color: \.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    CountrySituationSection(markup: "<b>지금 대한민국은</b><br>종교의 자유가 보장된 나라입니다.<br><br><b>둘째</b><br>본문", language: .korean)
        .appPreview()
}
