//
//  ContinentTabBar.swift
//  World
//

import DesignSystem
import SwiftUI

/// 3×2 캡슐 대륙 탭.
struct ContinentTabBar: View {
    @Binding var selection: ContinentFilter

    @Environment(\.theme) private var theme

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: theme.spacing(\.sm)), count: Layout.columns),
            spacing: theme.spacing(\.sm)
        ) {
            ForEach(ContinentFilter.allCases, id: \.self) { filter in
                tab(filter)
            }
        }
    }

    private func tab(_ filter: ContinentFilter) -> some View {
        let isSelected = filter == selection
        return Button {
            selection = filter
        } label: {
            Text(filter.title)
                .appText(\.bodyMedium, color: isSelected ? \.onAccent : \.textPrimary)
                .fontWeight(isSelected ? .bold : .medium)
                .lineLimit(1)
                .minimumScaleFactor(Layout.minimumScale)
                .frame(maxWidth: .infinity, minHeight: Layout.height)
                .background(isSelected ? theme.colors.accentFill : theme.colors.surface, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(isSelected ? theme.colors.accentFill : theme.colors.border)
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

private enum Layout {
    static let columns = 3
    static let height: CGFloat = 36
    static let minimumScale: CGFloat = 0.8
}

#Preview {
    @Previewable @State var selection = ContinentFilter.all
    ContinentTabBar(selection: $selection)
        .appPreview()
}
