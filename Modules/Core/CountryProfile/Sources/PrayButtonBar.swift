//
//  PrayButtonBar.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 화면 하단에 고정하는 기도 버튼. 호출부가 `.safeAreaInset(edge: .bottom)` 으로 붙인다.
///
/// 기도 전에는 강조 바탕에 "<나라>을 위해 기도했어요", 기도 후에는 강조 테두리에 체크와 "기도했어요".
/// 기도 후에는 버튼이 아니라 완료 표시라 누를 수 없다. `action` 은 기도 전 버튼에서만 불린다.
public struct PrayButtonBar: View {
    public init(countryName: String, isPrayed: Bool, action: @escaping () -> Void) {
        self.countryName = countryName
        self.isPrayed = isPrayed
        self.action = action
    }

    private let countryName: String
    private let isPrayed: Bool
    private let action: () -> Void

    @Environment(\.theme) private var theme

    public var body: some View {
        Group {
            if isPrayed {
                // 하루에 한 번만 누른다(기획서). 기도한 뒤에는 자정까지 누를 수 없는 완료 표시로 남는다.
                PrayedBadge()
            } else {
                Button(prayTitle, action: action)
                    .buttonStyle(.appPrimary(size: .large))
            }
        }
        .padding(.horizontal, theme.metrics.spacing.screenHorizontal)
        .padding(.top, theme.spacing(\.md))
        .padding(.bottom, Layout.bottomPadding)
        .background {
            theme.colors.background
                .opacity(Layout.backgroundOpacity)
                .overlay(alignment: .top) {
                    theme.colors.border.frame(height: Layout.borderHeight)
                }
                .ignoresSafeArea(edges: .bottom)
        }
        .sensoryFeedback(.success, trigger: isPrayed) { _, prayed in prayed }
    }

    /// 받침에 따라 을/를을 고른다.
    private var prayTitle: String {
        KoreanParticle.hasFinalConsonant(countryName)
            ? String(localized: "\(countryName)을 위해 기도했어요", bundle: .localizedModule)
            : String(localized: "\(countryName)를 위해 기도했어요", bundle: .localizedModule)
    }
}

/// 기도한 뒤의 완료 표시. 버튼 자리에 같은 크기로 흰 바탕, 강조 테두리, 체크와 "기도했어요".
///
/// 누를 수 없는 상태라 버튼이 아니라 글자로 둔다(VoiceOver 가 "흐리게 표시됨"으로 읽지 않게).
private struct PrayedBadge: View {
    @Environment(\.theme) private var theme

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: theme.radius(\.md), style: .continuous)
        Label {
            Text(String(localized: "기도했어요", bundle: .localizedModule))
        } icon: {
            Image(.checkmark)
                .fontWeight(.bold)
                .accessibilityHidden(true)
        }
        .labelStyle(.titleAndIcon)
        .appText(\.label, color: \.accent)
        .frame(maxWidth: .infinity, minHeight: Layout.buttonHeight)
        .background(theme.colors.surface, in: shape)
        .overlay { shape.strokeBorder(theme.colors.accent, lineWidth: Layout.prayedBorderWidth) }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
    }
}

private enum Layout {
    static let buttonHeight: CGFloat = 50
    static let prayedBorderWidth: CGFloat = 1.5
    static let bottomPadding: CGFloat = 14
    static let borderHeight: CGFloat = 1
    static let backgroundOpacity: Double = 0.95
}

#Preview("기도 전") {
    PrayButtonBar(countryName: "대한민국", isPrayed: false) {}
        .appPreview(padding: false)
}

#Preview("기도 후 · 다크") {
    PrayButtonBar(countryName: "미얀마", isPrayed: true) {}
        .appPreview(padding: false)
        .preferredColorScheme(.dark)
}
