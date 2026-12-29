//
//  CardDetailButton.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 카드 오른쪽 위에서 자세한 화면을 여는 글자 버튼("자세히 >").
struct CardDetailButton: View {
    let title: String
    let action: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacing(\.xxs)) {
                Text(title)
                Image(.forward)
                    .appIcon(\.xs, weight: .bold)
                    .accessibilityHidden(true)
            }
            .appText(\.bodySmall, color: \.accent)
            .fontWeight(.bold)
            .frame(minHeight: theme.metrics.minimumHitTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -Layout.outset)
    }
}

private enum Layout {
    /// 터치 영역을 44pt 로 두되 카드 높이는 늘리지 않는다.
    static let outset: CGFloat = 12
}

#Preview {
    CardDetailButton(title: "자세히") {}
        .appPreview()
}
