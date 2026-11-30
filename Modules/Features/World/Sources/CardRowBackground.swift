//
//  CardRowBackground.swift
//  World
//

import DesignSystem
import SwiftUI

/// plain `List` 행에 까는 둥근 카드 조각. 첫 행은 위, 마지막 행은 아래 모서리를 둥글게 하고
/// 마지막이 아니면 아래에 구분선을 긋는다.
///
/// insetGrouped 카드는 섹션마다 여백을 다르게 줄 수 없어(머리 영역은 전체 폭, 국가 카드는 색인 자리만큼 좁게)
/// 카드 모양을 행 배경으로 직접 그린다.
struct CardRowBackground: View {
    let isFirst: Bool
    let isLast: Bool
    let fill: KeyPath<ColorTokens, Color>

    @Environment(\.theme) private var theme
    @WorldScreenMargin private var screenMargin

    var body: some View {
        UnevenRoundedRectangle(
            topLeadingRadius: isFirst ? Layout.cornerRadius : 0,
            bottomLeadingRadius: isLast ? Layout.cornerRadius : 0,
            bottomTrailingRadius: isLast ? Layout.cornerRadius : 0,
            topTrailingRadius: isFirst ? Layout.cornerRadius : 0,
            style: .continuous
        )
        .fill(theme.colors[keyPath: fill])
        .overlay(alignment: .bottom) {
            if !isLast {
                theme.colors.separator.frame(height: Layout.separatorHeight)
            }
        }
        .padding(.leading, screenMargin)
        .padding(.trailing, WorldListLayout.cardTrailing)
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    static let separatorHeight: CGFloat = 1
}
