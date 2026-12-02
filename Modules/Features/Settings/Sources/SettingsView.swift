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

/// 설정 탭 첫 화면. 화면 모드, 글자 크기, 언어, 지원, 정보.
///
/// 화면 모드와 글자 크기는 바로 앱 전체에 적용된다. 오류 신고는 작성 화면을 열고, 보내고 돌아오면 토스트를 띄운다.
///
/// 묶음마다 제네릭이 아닌 작은 `View` 로 나눈다. 한 `body` 에 모든 줄을 펼치면 뷰 값이 커져서, 최적화하지 않은
/// 디버그 빌드가 실제 기기의 작은 메인 스레드 스택을 다 써 버린다(`EXC_BAD_ACCESS code=2`).
public struct SettingsView: View {
    public init(viewModel: SettingsViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: SettingsViewModel
    private let router: any Routing

    @Environment(\.theme) private var theme
    @State private var toast: AppToast?

    private var appearance: Binding<AppearanceMode> {
        Binding(get: { viewModel.appearance }, set: { viewModel.setAppearance($0) })
    }

    private var textSize: Binding<AppTextSize> {
        Binding(get: { viewModel.textSize }, set: { viewModel.setTextSize($0) })
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                AppScreenHeader(
                    // 언어별 앱스토어 이름 전체("AllEnds - …"). 앱스토어 이름과 글자 하나까지 같게 둔다.
                    eyebrow: String(localized: "AllEnds - 땅끝기도", bundle: .localizedModule),
                    title: String(localized: "설정", bundle: .localizedModule)
                )
                .padding(.top, theme.spacing(\.sm))
                SettingsSection(title: String(localized: "화면 모드", bundle: .localizedModule)) {
                    SettingsSegmentedPicker(options: AppearanceMode.allCases, selection: appearance, title: \.title)
                }
                SettingsSection(title: String(localized: "글자 크기", bundle: .localizedModule)) {
                    SettingsSegmentedPicker(options: AppTextSize.allCases, selection: textSize, title: \.title)
                }
                LanguageSection(language: viewModel.language) {
                    router.push(SettingsRoute.language)
                }
                SupportSection {
                    router.push(SettingsRoute.report)
                }
                InfoSection(versionStatus: viewModel.versionStatus, language: viewModel.language)
                Text(String(localized: "Olive Bridge", bundle: .localizedModule))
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
                toast = .success(String(localized: "신고를 보냈어요. 고맙습니다.", bundle: .localizedModule))
            }
            await viewModel.load()
        }
    }
}

// MARK: - 묶음

private struct LanguageSection: View {
    let language: AppLanguage
    let open: () -> Void

    var body: some View {
        SettingsSection(title: String(localized: "언어", bundle: .localizedModule), note: note) {
            SettingsCard {
                Button(action: open) {
                    SettingsRow(title: String(localized: "앱 언어", bundle: .localizedModule)) {
                        Text(language.endonym)
                            .appText(\.bodyMedium, color: \.textSecondary)
                        SettingsChevron()
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var note: String {
        AppLanguage.allCases.map(\.endonym).joined(separator: " · ")
    }
}

private struct SupportSection: View {
    let openReport: () -> Void

    var body: some View {
        SettingsSection(title: String(localized: "지원", bundle: .localizedModule)) {
            SettingsCard {
                Button(action: openReport) {
                    SettingsRow(
                        title: String(localized: "오류 신고", bundle: .localizedModule),
                        subtitle: String(localized: "앱 문제나 잘못된 정보를 알려주세요", bundle: .localizedModule)
                    ) {
                        SettingsChevron()
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct InfoSection: View {
    let versionStatus: VersionStatus
    let language: AppLanguage

    var body: some View {
        SettingsSection(title: String(localized: "정보", bundle: .localizedModule)) {
            SettingsCard {
                VersionRow(status: versionStatus)
                SettingsDivider()
                DataSourceRow()
                SettingsDivider()
                SettingsRow(title: String(localized: "사진 크레딧", bundle: .localizedModule)) {
                    SettingsDetailText(text: String(localized: "Unsplash 작가", bundle: .localizedModule))
                }
                SettingsDivider()
                SettingsRow(title: String(localized: "지도", bundle: .localizedModule)) {
                    SettingsDetailText(text: String(localized: "Made with Natural Earth", bundle: .localizedModule))
                }
                SettingsDivider()
                PrivacyPolicyRow(language: language)
            }
        }
    }
}

// MARK: - 행

private struct VersionRow: View {
    let status: VersionStatus

    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL

    private var title: String {
        String(localized: "앱 버전", bundle: .localizedModule)
    }

    var body: some View {
        switch status {
        case let .updateAvailable(current, latest, storeURL):
            // 줄 전체가 App Store 를 연다. 업데이트 표시는 버튼 모양의 표지다.
            Button {
                openURL(storeURL)
            } label: {
                SettingsRow(title: title, subtitle: String(localized: "현재 \(current) · 최신 \(latest)", bundle: .localizedModule)) {
                    Text(String(localized: "업데이트", bundle: .localizedModule))
                        .appText(\.bodySmall, color: \.onAccent)
                        .fontWeight(.bold)
                        .padding(.horizontal, Layout.badgeHorizontal)
                        .padding(.vertical, Layout.badgeVertical)
                        .background(theme.colors.accentFill, in: Capsule())
                }
            }
            .buttonStyle(.plain)
        case let .upToDate(current):
            SettingsRow(title: title, subtitle: String(localized: "현재 \(current)", bundle: .localizedModule)) {
                SettingsDetailText(text: String(localized: "최신 버전", bundle: .localizedModule))
            }
        case let .unknown(current):
            SettingsRow(title: title, subtitle: String(localized: "현재 \(current)", bundle: .localizedModule)) {
                EmptyView()
            }
        }
    }
}

private struct DataSourceRow: View {
    var body: some View {
        if let url = ExternalLink.joshuaProject {
            Link(destination: url) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private var content: some View {
        SettingsRow(title: String(localized: "데이터 출처", bundle: .localizedModule)) {
            // 누르면 Joshua Project 를 연다. 나라·세계 화면의 출처 링크와 같은 색으로 링크임을 보인다.
            SettingsDetailText(text: String(localized: "Joshua Project", bundle: .localizedModule), color: \.accent)
        }
    }
}

/// 누르면 개인정보 처리방침을 앱 언어로 Safari 에서 연다. 데이터 출처 줄과 같은 방식이고,
/// 화면 이동(chevron)이 아니라 바깥 링크라 오른쪽 표지를 같은 `accent` 색으로 둔다.
private struct PrivacyPolicyRow: View {
    let language: AppLanguage

    var body: some View {
        if let url = PrivacyPolicyLink.url(language: language) {
            Link(destination: url) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private var content: some View {
        SettingsRow(title: String(localized: "개인정보 처리방침", bundle: .localizedModule)) {
            Image(.externalLink)
                .appIcon(\.sm, weight: .semibold)
                .appForeground(\.accent)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - 부품

private struct SettingsSection<Content: View>: View {
    let title: String
    var note: String?
    @ViewBuilder let content: Content

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(title)
                .appText(\.bodySmall, color: \.textSecondary)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            content
            if let note {
                Text(note)
                    .appText(\.caption, color: \.textSecondary)
                    .padding(.horizontal, theme.spacing(\.xs))
            }
        }
    }
}

private struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous))
    }
}

private struct SettingsRow<Trailing: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder let trailing: Trailing

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing(\.md)) {
            VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
                Text(title)
                    .appText(\.bodyReading, color: \.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .appText(\.caption, color: \.textSecondary)
                }
            }
            Spacer(minLength: theme.spacing(\.sm))
            trailing
        }
        .padding(.horizontal, theme.spacing(\.lg))
        .padding(.vertical, Layout.rowVertical)
        .frame(minHeight: Layout.rowMinHeight)
        .contentShape(Rectangle())
    }
}

private struct SettingsDetailText: View {
    let text: String
    var color: KeyPath<ColorTokens, Color> = \.textSecondary

    var body: some View {
        Text(text)
            .appText(\.bodySmall, color: color)
    }
}

private struct SettingsChevron: View {
    var body: some View {
        Image(.forward)
            .appIcon(\.sm, weight: .semibold)
            .appForeground(\.textTertiary)
            .accessibilityHidden(true)
    }
}

private struct SettingsDivider: View {
    @Environment(\.theme) private var theme

    var body: some View {
        theme.colors.separator.frame(height: Layout.dividerHeight)
    }
}

private enum Layout {
    static let sectionSpacing: CGFloat = 20
    static let cardRadius: CGFloat = 14
    static let rowVertical: CGFloat = 10
    static let rowMinHeight: CGFloat = 48
    static let dividerHeight: CGFloat = 1
    static let badgeHorizontal: CGFloat = 14
    static let badgeVertical: CGFloat = 7
}
