//
//  WorldListHeaderRow.swift
//  World
//

import SwiftUI

/// 카드 위 머리 글자(색인 키, '고정한 나라') 행의 모양. 배경과 구분선 없이 카드 앞 여백에 맞춘다.
private struct WorldListHeaderRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.top, Layout.top)
            .padding(.bottom, Layout.bottom)
            .listRowInsets(
                EdgeInsets(
                    top: 0,
                    leading: WorldListLayout.headerLeading,
                    bottom: 0,
                    trailing: WorldListLayout.rowTrailing
                )
            )
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

extension View {
    func worldListHeaderRow() -> some View {
        modifier(WorldListHeaderRow())
    }
}

private enum Layout {
    static let top: CGFloat = 12
    static let bottom: CGFloat = 6
}
