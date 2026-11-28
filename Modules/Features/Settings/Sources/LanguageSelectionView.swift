//
//  LanguageSelectionView.swift
//  Settings
//

import DesignSystem
import Domain
import SwiftUI

/// 앱 언어 선택. 7개 언어를 각 언어의 이름으로 보이고 고른 언어에 체크한다.
///
/// 지금은 선택 표시만 바꾸고 적용하지 않는다.
public struct LanguageSelectionView: View {
    public init() {}

    @Environment(\.theme) private var theme
    @State private var selection = AppLanguage.current

    public var body: some View {
        List(AppLanguage.allCases, id: \.self) { language in
            Button {
                selection = language
            } label: {
                HStack {
                    Text(language.endonym)
                        .appText(\.bodyLarge, color: \.textPrimary)
                    Spacer()
                    if language == selection {
                        Image(.checkmark)
                            .appIcon(\.sm, weight: .semibold)
                            .appForeground(\.accent)
                            .accessibilityHidden(true)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .listRowBackground(theme.colors.surface)
            .accessibilityAddTraits(language == selection ? [.isSelected] : [])
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "앱 언어", bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        LanguageSelectionView()
    }
    .appPreview(padding: false)
}
