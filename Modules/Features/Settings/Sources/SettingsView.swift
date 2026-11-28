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
/// 화면 모드와 언어는 선택 표시만 바꾸고, 오류 신고와 업데이트는 아직 동작하지 않는다.
public struct SettingsView: View {
    /// - Parameters:
    ///   - appVersion: 설치된 앱 버전.
    ///   - latestVersion: App Store 의 최신 버전. 현재와 다를 때만 "업데이트"를 보인다.
    public init(appVersion: String, latestVersion: String, router: any Routing) {
        self.appVersion = appVersion
        self.latestVersion = latestVersion
        self.router = router
    }

    private let appVersion: String
    private let latestVersion: String
    private let router: any Routing

    @Environment(\.theme) private var theme
    @State private var appearance = AppearanceMode.system

    /// 기능 단계에서 버전 비교로 바꾼다. 지금은 문자열이 다르면 새 버전이 있다고 본다.
    private var hasUpdate: Bool {
        !latestVersion.isEmpty && latestVersion != appVersion
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                Text(String(localized: "설정", bundle: .module))
                    .appText(\.display, color: \.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, theme.spacing(\.sm))
                section(String(localized: "화면 모드", bundle: .module)) {
                    AppearanceModePicker(selection: $appearance)
                }
                section(String(localized: "언어", bundle: .module), note: languageNote) {
                    card {
                        Button {
                            router.push(SettingsRoute.language)
                        } label: {
                            row(String(localized: "앱 언어", bundle: .module)) {
                                Text(AppLanguage.current.endonym)
                                    .appText(\.bodyMedium, color: \.textSecondary)
                                chevron
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                section(
                    String(localized: "지원", bundle: .module),
                    note: String(localized: "메일 앱이 열리고, 앱 버전·기기·언어 정보가 함께 담겨요.", bundle: .module)
                ) {
                    card {
                        // 메일 작성은 기능 단계에서 붙인다.
                        Button {} label: {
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
    }

    // MARK: - 행

    private var versionRow: some View {
        row(
            String(localized: "앱 버전", bundle: .module),
            subtitle: String(localized: "현재 \(appVersion) · 최신 \(latestVersion)", bundle: .module)
        ) {
            if hasUpdate {
                // App Store 열기는 기능 단계에서 붙인다.
                Button(String(localized: "업데이트", bundle: .module)) {}
                    .appText(\.bodySmall, color: \.onAccent)
                    .fontWeight(.bold)
                    .padding(.horizontal, Layout.badgeHorizontal)
                    .padding(.vertical, Layout.badgeVertical)
                    .background(theme.colors.accentFill, in: Capsule())
                    .buttonStyle(.plain)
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

#Preview {
    NavigationStack {
        SettingsView(appVersion: "1.0.0", latestVersion: "1.1.0", router: Router())
    }
    .appPreview(padding: false)
}
