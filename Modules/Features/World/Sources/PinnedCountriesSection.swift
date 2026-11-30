//
//  PinnedCountriesSection.swift
//  World
//

import DesignSystem
import SwiftUI

/// 목록 맨 위 '고정한 나라' 카드. 고정한 순서대로 보이고, 편집 중에는 끌어서 순서를 바꾼다.
///
/// 끌기(`onMove`)와 길게 누르기 메뉴가 부딪히지 않도록 편집 중에만 순서를 바꾸고 메뉴를 끈다.
struct PinnedCountriesSection: View {
    let iso2s: [String]
    let isEditing: Bool
    let onToggleEditing: () -> Void
    let onOpen: (String) -> Void
    let onUnpin: (String) -> Void
    let onMove: (IndexSet, Int) -> Void

    @Environment(\.theme) private var theme
    @WorldScreenMargin private var screenMargin

    var body: some View {
        Section {
            header
                .worldListHeaderRow()
            ForEach(iso2s, id: \.self) { iso2 in
                CountryListRow(
                    iso2: iso2,
                    isPinned: true,
                    onOpen: { onOpen(iso2) },
                    onTogglePin: { onUnpin(iso2) }
                )
                .listRowInsets(WorldListLayout.rowInsets(screen: screenMargin))
                .listRowSeparator(.hidden)
                .listRowBackground(
                    CardRowBackground(isFirst: iso2 == iso2s.first, isLast: iso2 == iso2s.last, fill: \.accentTint)
                )
                .swipeActions(edge: .trailing) {
                    Button(PinStyle.actionTitle(isPinned: true)) { onUnpin(iso2) }
                        .tint(theme.colors.textSecondary)
                }
                .contextMenu(isEditing ? nil : ContextMenu {
                    Button(PinStyle.actionTitle(isPinned: true), systemImage: PinStyle.icon(isPinned: false).systemName) {
                        onUnpin(iso2)
                    }
                })
            }
            .onMove(perform: isEditing ? onMove : nil)
        }
    }

    private var header: some View {
        HStack {
            Text(String(localized: "고정한 나라", bundle: .localizedModule))
                .appText(\.caption, color: \.accent)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if iso2s.count >= WorldListState.minimumReorderCount {
                Button(
                    isEditing
                        ? String(localized: "완료", bundle: .localizedModule)
                        : String(localized: "순서 바꾸기", bundle: .localizedModule),
                    action: onToggleEditing
                )
                .appText(\.caption, color: \.accent)
                .buttonStyle(.borderless)
            }
        }
    }
}
