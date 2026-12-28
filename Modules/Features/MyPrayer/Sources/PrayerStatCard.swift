//
//  PrayerStatCard.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 작은 흰 카드 하나. 라벨과 굵은 값("총 42일"). `detail` 을 주면 오른쪽 위에 자세한 화면을 여는 버튼을 둔다.
struct PrayerStatCard: View {
    let title: String
    let value: String
    var detail: Detail?

    struct Detail {
        let title: String
        let action: () -> Void
    }

    @Environment(\.theme) private var theme

    var body: some View {
        content
            .padding(theme.spacing(\.lg))
            // 나란히 둔 카드끼리 높이를 맞춘다.
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                theme.colors.surface,
                in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
            )
            .accessibilityElement(children: detail == nil ? .combine : .contain)
    }

    /// 글자가 커서 라벨과 버튼이 한 줄에 들어가지 않으면 버튼을 값 아래로 내린다.
    @ViewBuilder
    private var content: some View {
        if let detail {
            ViewThatFits(in: .horizontal) {
                VStack(alignment: .leading, spacing: theme.spacing(\.xs)) {
                    HStack {
                        titleText
                        Spacer(minLength: theme.spacing(\.xs))
                        CardDetailButton(title: detail.title, action: detail.action)
                            .padding(.vertical, -Layout.detailOutset)
                    }
                    valueText
                }
                VStack(alignment: .leading, spacing: theme.spacing(\.xs)) {
                    titleText
                    valueText
                    CardDetailButton(title: detail.title, action: detail.action)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: theme.spacing(\.xs)) {
                titleText
                valueText
            }
        }
    }

    private var titleText: some View {
        Text(title)
            .appText(\.caption, color: \.textSecondary)
    }

    private var valueText: some View {
        Text(value)
            .appText(\.figureLarge, color: \.textPrimary)
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    /// 버튼이 라벨보다 높아 옆 카드와 줄이 어긋나지 않게 한다.
    static let detailOutset: CGFloat = 4
}

#Preview {
    HStack {
        PrayerStatCard(title: "기도한 날", value: "총 42일")
        PrayerStatCard(title: "이번 달", value: "18일", detail: .init(title: "월별 보기") {})
    }
    .fixedSize(horizontal: false, vertical: true)
    .appPreview()
}
