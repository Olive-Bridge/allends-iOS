//
//  PrayButton.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 국가 화면 내용 맨 아래의 기도 버튼. 내용을 다 읽은 뒤 누르도록 고정하지 않고 스크롤 끝에 둔다.
///
/// 기도 전에는 강조 바탕에 "<나라>을 위해 기도했어요", 기도 후에는 강조 테두리에 체크와 "기도했어요".
/// 기도 후에는 버튼이 아니라 완료 표시라 누를 수 없다. `action` 은 기도 전 버튼에서만 불린다.
public struct PrayButton: View {
    public init(countryName: String, isPrayed: Bool, action: @escaping () -> Void) {
        self.countryName = countryName
        self.isPrayed = isPrayed
        self.action = action
    }

    private let countryName: String
    private let isPrayed: Bool
    private let action: () -> Void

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
}

#Preview("기도 전") {
    PrayButton(countryName: "대한민국", isPrayed: false) {}
        .appPreview()
}

#Preview("기도 후 · 다크") {
    PrayButton(countryName: "미얀마", isPrayed: true) {}
        .appPreview()
        .preferredColorScheme(.dark)
}
