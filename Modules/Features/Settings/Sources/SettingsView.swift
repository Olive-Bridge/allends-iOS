//
//  SettingsView.swift
//  Settings
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SettingsInterface
import SwiftUI

/// 설정 탭 첫 화면. 화면 모드, 언어, 지원, 정보.
///
/// 화면 모드는 바로 앱 전체에 적용된다. 오류 신고는 작성 화면을 열고, 보내고 돌아오면 토스트를 띄운다.
public struct SettingsView: View {
    public init(viewModel: SettingsViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: SettingsViewModel
    private let router: any Routing

    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @State private var toast: AppToast?

    private var appearance: Binding<AppearanceMode> {
        Binding(get: { viewModel.appearance }, set: { viewModel.setAppearance($0) })
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                Text(String(localized: "설정", bundle: .module))
                    .appText(\.display, color: \.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, theme.spacing(\.sm))
                section(String(localized: "화면 모드", bundle: .module)) {
                    AppearanceModePicker(selection: appearance)
                }
                section(String(localized: "언어", bundle: .module), note: languageNote) {
                    card {
                        Button {
                            router.push(SettingsRoute.language)
                        } label: {
                            row(String(localized: "앱 언어", bundle: .module)) {
                                Text(viewModel.language.endonym)
                                    .appText(\.bodyMedium, color: \.textSecondary)
                                chevron
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                section(String(localized: "지원", bundle: .module)) {
                    card {
                        Button {
                            router.push(SettingsRoute.report)
                        } label: {
                            row(
                                String(localized: "오류 신고", bundle: .module),
                                subtitle: String(localized: "앱 문제나 잘못된 정보를 알려주세요", bundle: .module)
                            ) {
                                chevron
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                section(String(localized: "정보", bundle: .module)) {
                    card {
                        versionRow
                        divider
                        dataSourceRow
                        divider
                        row(String(localized: "사진 크레딧", bundle: .module)) {
                            detailText(String(localized: "Unsplash 작가", bundle: .module))
                        }
                        divider
                        row(String(localized: "지도", bundle: .module)) {
                            detailText(String(localized: "Made with Natural Earth", bundle: .module))
                        }
                    }
                }
                Text(String(localized: "Olive Bridge", bundle: .module))
                    .appText(\.caption, color: \.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, theme.spacing(\.xl))
            }
            .appScreenPadding()
            .appReadableWidth()
        }
        .background(theme.colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .appToast($toast)
        .task {
            if viewModel.takeReportSent() {
                toast = .success(String(localized: "신고를 보냈어요. 고맙습니다.", bundle: .module))
            }
            await viewModel.load()
        }
    }

    // MARK: - 행

    @ViewBuilder
    private var versionRow: some View {
        let title = String(localized: "앱 버전", bundle: .module)
        switch viewModel.versionStatus {
        case let .updateAvailable(current, latest, storeURL):
            // 줄 전체가 App Store 를 연다. 업데이트 표시는 버튼 모양의 표지다.
            Button {
                openURL(storeURL)
            } label: {
                row(title, subtitle: String(localized: "현재 \(current) · 최신 \(latest)", bundle: .module)) {
                    Text(String(localized: "업데이트", bundle: .module))
                        .appText(\.bodySmall, color: \.onAccent)
                        .fontWeight(.bold)
                        .padding(.horizontal, Layout.badgeHorizontal)
                        .padding(.vertical, Layout.badgeVertical)
                        .background(theme.colors.accentFill, in: Capsule())
                }
            }
            .buttonStyle(.plain)
        case let .upToDate(current):
            row(title, subtitle: String(localized: "현재 \(current)", bundle: .module)) {
                detailText(String(localized: "최신 버전", bundle: .module))
            }
        case let .unknown(current):
            row(title, subtitle: String(localized: "현재 \(current)", bundle: .module)) {
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private var dataSourceRow: some View {
        let content = row(String(localized: "데이터 출처", bundle: .module)) {
            detailText(String(localized: "Joshua Project", bundle: .module))
        }
        if let url = ExternalLink.joshuaProject {
            Link(destination: url) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private func row(
        _ title: String,
        subtitle: String? = nil,
        @ViewBuilder trailing: () -> some View
    ) -> some View {
        HStack(spacing: theme.spacing(\.md)) {
            VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
                Text(title)
                    .appText(\.bodyMedium, color: \.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .appText(\.caption, color: \.textSecondary)
                }
            }
            Spacer(minLength: theme.spacing(\.sm))
            trailing()
        }
        .padding(.horizontal, theme.spacing(\.lg))
        .padding(.vertical, Layout.rowVertical)
        .frame(minHeight: Layout.rowMinHeight)
        .contentShape(Rectangle())
    }

    private func detailText(_ text: String) -> some View {
        Text(text)
            .appText(\.bodySmall, color: \.textSecondary)
    }

    private var chevron: some View {
        Image(.forward)
            .appIcon(\.sm, weight: .semibold)
            .appForeground(\.textTertiary)
            .accessibilityHidden(true)
    }

    // MARK: - 묶음

    private func section(
        _ title: String,
        note: String? = nil,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(title)
                .appText(\.bodySmall, color: \.textSecondary)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            content()
            if let note {
                Text(note)
                    .appText(\.caption, color: \.textSecondary)
                    .padding(.horizontal, theme.spacing(\.xs))
            }
        }
    }

    private func card(@ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous))
    }

    private var divider: some View {
        theme.colors.separator.frame(height: Layout.dividerHeight)
    }

    private var languageNote: String {
        AppLanguage.allCases.map(\.endonym).joined(separator: " · ")
    }
}

private enum Layout {
    static let sectionSpacing: CGFloat = 24
    static let cardRadius: CGFloat = 14
    static let rowVertical: CGFloat = 10
    static let rowMinHeight: CGFloat = 52
    static let dividerHeight: CGFloat = 1
    static let badgeHorizontal: CGFloat = 14
    static let badgeVertical: CGFloat = 7
}
