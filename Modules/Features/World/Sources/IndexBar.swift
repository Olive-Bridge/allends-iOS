//
//  IndexBar.swift
//  World
//

import DesignSystem
import SwiftUI

/// 목록 오른쪽 초성 색인. 해당 섹션이 있으면 강조색, 없으면 흐린 색이고 누를 수 없다.
struct IndexBar: View {
    let keys: [String]
    let availableKeys: Set<String>
    let onSelect: (String) -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: Layout.spacing) {
            ForEach(keys, id: \.self) { key in
                let isAvailable = availableKeys.contains(key)
                Button {
                    onSelect(key)
                } label: {
                    Text(key)
                        .appText(\.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(isAvailable ? theme.colors.accent : theme.colors.textDisabled)
                        .frame(width: Layout.width, height: Layout.keyHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!isAvailable)
                .accessibilityLabel(String(localized: "\(key)(으)로 이동", bundle: .module))
            }
        }
    }
}

private enum Layout {
    static let width: CGFloat = 24
    static let keyHeight: CGFloat = 22
    static let spacing: CGFloat = 2
}

#Preview {
    IndexBar(keys: IndexKey.koreanKeys, availableKeys: ["ㄱ", "ㅁ"]) { _ in }
        .appPreview()
}
