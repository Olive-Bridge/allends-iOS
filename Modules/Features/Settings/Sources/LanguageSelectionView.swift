//
//  LanguageSelectionView.swift
//  Settings
//

import DesignSystem
import Domain
import SwiftUI

/// 앱 언어 선택. 7개 언어를 각 언어의 이름으로 보이고 고른 언어에 체크한다.
///
/// 고르면 서버 데이터·국가명·정렬은 바로, 화면 문구는 앱을 다시 열 때 바뀐다. 그 안내를 목록 아래에 둔다.
public struct LanguageSelectionView: View {
    public init(viewModel: LanguageSelectionViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    @State private var viewModel: LanguageSelectionViewModel
    @Environment(\.theme) private var theme

    private var selection: AppLanguage {
        viewModel.selection
    }

    public var body: some View {
        List {
            Section {
                ForEach(AppLanguage.allCases, id: \.self, content: row)
            } footer: {
                Text(String(localized: "앱을 다시 열면 화면 문구가 바뀌어요.", bundle: .module))
                    .appText(\.caption, color: \.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "앱 언어", bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ language: AppLanguage) -> some View {
        Button {
            viewModel.select(language)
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
}
