//
//  UnreachedDefinitionView.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 미전도 기준 안내 시트의 내용. `appFittedSheet` 안에 둔다.
///
/// ```swift
/// content.appFittedSheet(isPresented: $isShowingDefinition) {
///     UnreachedDefinitionView()
/// }
/// ```
public struct UnreachedDefinitionView: View {
    public init() {}

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
            VStack(alignment: .leading, spacing: Layout.titleBodySpacing) {
                Text(String(localized: "미전도 종족이란?", bundle: .localizedModule))
                    .appText(\.titleSmall, color: \.textPrimary)
                    .fontWeight(.bold)
                    .accessibilityAddTraits(.isHeader)
                Text(String(localized: "스스로 복음을 전할 현지 교회 공동체가 아직 없는 종족이에요.", bundle: .localizedModule))
                    .appText(\.bodyMedium, color: \.textSecondary)
            }
            criteriaBox
            VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                term(
                    String(localized: "기독교인", bundle: .localizedModule),
                    String(localized: "스스로 기독교인이라고 밝힌 모든 사람이에요. 가톨릭, 정교회 등도 포함돼요.", bundle: .localizedModule)
                )
                term(
                    String(localized: "복음주의자", bundle: .localizedModule),
                    String(
                        localized: "기독교인 가운데 성경의 권위, 오직 그리스도를 통한 구원, 개인적인 회심, 전도를 중요하게 여기는 사람들이에요.",
                        bundle: .localizedModule
                    )
                )
            }
            readingGuide
            source
            Button(String(localized: "확인", bundle: .localizedModule)) { dismiss() }
                .buttonStyle(.appPrimary(size: .large))
        }
    }

    private var criteriaBox: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(String(localized: "두 조건을 모두 만족하면 미전도 종족이에요", bundle: .localizedModule))
                .appText(\.bodySmall, color: \.textSecondary)
            HStack(alignment: .top, spacing: theme.spacing(\.sm)) {
                criterion(
                    String(localized: "기독교인", bundle: .localizedModule),
                    String(localized: "5% 이하", bundle: .localizedModule)
                )
                criterion(
                    String(localized: "복음주의자", bundle: .localizedModule),
                    String(localized: "2% 이하", bundle: .localizedModule)
                )
            }
        }
        .padding(.vertical, Layout.boxVerticalPadding)
        .padding(.horizontal, theme.spacing(\.lg))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.accentTint, in: RoundedRectangle(cornerRadius: Layout.boxRadius, style: .continuous))
    }

    private func criterion(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
            Text(title)
                .appText(\.bodySmall, color: \.textSecondary)
            Text(value)
                .appText(\.figureMedium, color: \.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func term(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: Layout.titleBodySpacing) {
            Text(title)
                .appText(\.bodyMedium, color: \.textPrimary)
                .fontWeight(.bold)
            Text(description)
                .appText(\.bodySmall, color: \.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var readingGuide: some View {
        VStack(alignment: .leading, spacing: Layout.titleBodySpacing) {
            reading(
                String(localized: "미전도 인구", bundle: .localizedModule),
                String(localized: "미전도 종족에 속한 사람 수 ÷ 전체 인구", bundle: .localizedModule)
            )
            reading(
                String(localized: "미전도 종족", bundle: .localizedModule),
                String(localized: "미전도 종족 수 ÷ 전체 종족 수", bundle: .localizedModule)
            )
            Text(String(localized: "기독교인이 많은 나라도 그 안의 소수 종족이 미전도이면 미전도 종족 비율이 높게 나올 수 있어요.", bundle: .localizedModule))
                .appText(\.bodySmall, color: \.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, Layout.boxVerticalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) {
            theme.colors.separator.frame(height: Layout.dividerHeight)
        }
    }

    private func reading(_ title: String, _ formula: String) -> some View {
        (Text(title).fontWeight(.bold).foregroundStyle(theme.colors.textPrimary) + Text(" ") + Text(formula))
            .appText(\.bodySmall, color: \.textSecondary)
    }

    @ViewBuilder
    private var source: some View {
        if let url = ExternalLink.joshuaProjectDefinitions {
            HStack(spacing: 0) {
                Text(String(localized: "기준: ", bundle: .localizedModule))
                Link(String(localized: "Joshua Project", bundle: .localizedModule), destination: url)
                    .foregroundStyle(theme.colors.accent)
            }
            .appText(\.footnote, color: \.textSecondary)
        }
    }
}

private enum Layout {
    static let sectionSpacing: CGFloat = 18
    /// 소제목과 본문 사이. 본문 줄 사이보다 넓어야 묶음으로 읽힌다.
    static let titleBodySpacing: CGFloat = 6
    static let boxVerticalPadding: CGFloat = 14
    static let boxRadius: CGFloat = 14
    static let dividerHeight: CGFloat = 1
}

#Preview {
    Color.clear
        .appFittedSheet(isPresented: .constant(true)) {
            UnreachedDefinitionView()
        }
        .appPreview()
}

#Preview("다크") {
    Color.clear
        .appFittedSheet(isPresented: .constant(true)) {
            UnreachedDefinitionView()
        }
        .appPreview()
        .preferredColorScheme(.dark)
}
