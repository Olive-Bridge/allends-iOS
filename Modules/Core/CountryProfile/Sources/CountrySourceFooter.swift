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
    /// 수치를 보여 줄 때만 출처 표기를 단다. 수치가 없으면(`stats == nil`) 표기와 "추정치" 안내를 숨긴다.
    let showsAttribution: Bool

    @Environment(\.theme) private var theme

    var body: some View {
        let sourceLine = sourceLine
        if sourceLine != nil || showsAttribution {
            // 출처와 Joshua Project 표기는 다른 정보라, 둘 사이를 출처 안의 행간보다 넓게 띄워 묶음을 나눈다.
            VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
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

    /// 세계 탭과 같은 표기("Joshua Project" 만 링크)를 쓴다. 서버 `attribution` 은 문구 전체가 링크라 쓰지 않는다.
    private var attributionText: AttributedString {
        JoshuaProjectAttribution.text(suffix: String(localized: " · 모든 수치는 추정치입니다", bundle: .localizedModule))
    }
}

#if DEBUG
    #Preview {
        CountrySourceFooter(
            sources: CountryDetail.sample.sources,
            writtenOn: CountryDetail.sample.content?.writtenOn,
            showsAttribution: true
        )
        .appPreview()
    }
#endif
