//
//  DefinitionInfoButton.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 미전도 기준 안내를 여는 i 버튼. 오늘의 나라 정보 카드와 세계 현황 카드가 함께 쓴다.
public struct DefinitionInfoButton: View {
    public init(tint: KeyPath<ColorTokens, Color>, action: @escaping () -> Void) {
        self.tint = tint
        self.action = action
    }

    private let tint: KeyPath<ColorTokens, Color>
    private let action: () -> Void

    @Environment(\.theme) private var theme

    public var body: some View {
        Button(action: action) {
            Image(systemName: Symbol.info)
                .font(.body)
                .foregroundStyle(theme.colors[keyPath: tint])
                .frame(width: Layout.hitSize, height: Layout.hitSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(-Layout.outset)
        .accessibilityLabel(String(localized: "미전도 기준 보기", bundle: .module))
    }
}

private enum Symbol {
    /// AppIcon.info 는 채운 원이라 시안의 선 아이콘과 다르다.
    static let info = "info.circle"
}

private enum Layout {
    static let hitSize: CGFloat = 44
    /// 터치 영역은 44pt 로 두고 줄 높이는 늘리지 않는다.
    static let outset: CGFloat = 12
}

#Preview {
    DefinitionInfoButton(tint: \.textTertiary) {}
        .appPreview()
}
