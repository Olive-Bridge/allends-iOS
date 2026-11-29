//
//  CountrySourceFooter.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 출처, 작성일, Joshua Project 표기. 보여 줄 글이 없으면 여백까지 통째로 비운다.
struct CountrySourceFooter: View {
    let sources: [String]
    /// 본문 작성일. 본문이 없으면 `nil`.
    let writtenOn: LocalDate?
    /// 수치 출처 표기(서버가 문구와 링크를 준다).
    let attribution: DataAttribution
    /// 수치를 보여 줄 때만 출처 표기를 단다. 수치가 없으면(`stats == nil`) 표기와 "추정치" 안내를 숨긴다.
    let showsAttribution: Bool

    @Environment(\.theme) private var theme

    var body: some View {
        let sourceLine = sourceLine
        if sourceLine != nil || showsAttribution {
            VStack(alignment: .leading, spacing: 0) {
                if let sourceLine {
                    Text(sourceLine)
                }
                if showsAttribution {
                    Text(attributionText)
                }
            }
            .appText(\.footnote, color: \.textSecondary)
            .tint(theme.colors.accent)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, theme.spacing(\.lg))
        }
    }

    private var sourceLine: String? {
        SourceLine.text(sources: sources, date: writtenOn.flatMap { SourceLine.formattedDate($0) })
    }

    private var attributionText: AttributedString {
        var link = AttributedString(attribution.text)
        link.link = attribution.url
        return link + AttributedString(String(localized: " · 모든 수치는 추정치입니다", bundle: .localizedModule))
    }
}

#if DEBUG
    #Preview {
        CountrySourceFooter(
            sources: CountryDetail.sample.sources,
            writtenOn: CountryDetail.sample.content?.writtenOn,
            attribution: CountryDetail.sample.attribution,
            showsAttribution: true
        )
        .appPreview()
    }
#endif
