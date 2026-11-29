//
//  CountryListRow.swift
//  World
//

import CountryProfile
import DesignSystem
import Domain
import SwiftUI

/// 국가 목록 한 행. 국기, 이름, 핀 버튼.
///
/// 행을 누르면 `onOpen`, 핀을 누르면 `onTogglePin` 이다. 두 버튼이 따로 눌리도록 핀은 borderless 다.
struct CountryListRow: View {
    let iso2: String
    let isPinned: Bool
    let onOpen: () -> Void
    let onTogglePin: () -> Void

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: theme.spacing(\.md)) {
            Button(action: onOpen) {
                HStack(spacing: theme.spacing(\.md)) {
                    if let flag = CountryFlag.emoji(iso2: iso2) {
                        Text(flag)
                            .font(.title2)
                            .accessibilityHidden(true)
                    }
                    Text(CountryDetail.displayName(iso2: iso2, locale: locale))
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(action: onTogglePin) {
                Image(systemName: PinStyle.symbol(isPinned: isPinned))
                    .font(.body)
                    .foregroundStyle(isPinned ? theme.colors.accent : theme.colors.textTertiary)
                    .frame(width: Layout.pinSize, height: Layout.pinSize)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(PinStyle.actionTitle(isPinned: isPinned))
        }
    }
}

private enum Layout {
    static let pinSize: CGFloat = 44
}

#Preview {
    List {
        CountryListRow(iso2: "KR", isPinned: false, onOpen: {}, onTogglePin: {})
        CountryListRow(iso2: "MM", isPinned: true, onOpen: {}, onTogglePin: {})
    }
    .appPreview(padding: false)
}
