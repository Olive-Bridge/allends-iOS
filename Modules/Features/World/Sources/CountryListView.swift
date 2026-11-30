//
//  CountryListView.swift
//  World
//

import DesignSystem
import SwiftUI

/// 색인 키별 둥근 카드들. plain `List` 안에 둔다.
///
/// 색인을 누르면 `scrollTo(키)` 로 이동하므로 머리 행의 id 가 색인 키다.
struct CountryListView: View {
    let sections: [CountrySection]
    let onOpen: (String) -> Void
    let onPin: (String) -> Void

    @Environment(\.theme) private var theme
    @WorldScreenMargin private var screenMargin

    var body: some View {
        ForEach(sections) { section in
            Section {
                Text(section.key)
                    .appText(\.caption, color: \.textSecondary)
                    .fontWeight(.bold)
                    .accessibilityAddTraits(.isHeader)
                    .worldListHeaderRow()
                    .id(section.key)
                ForEach(section.iso2s, id: \.self) { iso2 in
                    CountryListRow(
                        iso2: iso2,
                        isPinned: false,
                        onOpen: { onOpen(iso2) },
                        onTogglePin: { onPin(iso2) }
                    )
                    .listRowInsets(WorldListLayout.rowInsets(screen: screenMargin))
                    .listRowSeparator(.hidden)
                    .listRowBackground(
                        CardRowBackground(
                            isFirst: iso2 == section.iso2s.first,
                            isLast: iso2 == section.iso2s.last,
                            fill: \.surface
                        )
                    )
                    .swipeActions(edge: .trailing) {
                        Button(PinStyle.actionTitle(isPinned: false)) { onPin(iso2) }
                            .tint(theme.colors.accentFill)
                    }
                    .contextMenu {
                        Button(PinStyle.actionTitle(isPinned: false), systemImage: PinStyle.icon(isPinned: true).systemName) {
                            onPin(iso2)
                        }
                    }
                }
            }
        }
    }
}
