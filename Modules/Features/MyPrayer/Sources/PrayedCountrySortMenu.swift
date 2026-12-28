//
//  PrayedCountrySortMenu.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 기도한 나라의 정렬 메뉴. 지금 기준("최신순")과 아래 화살표를 보인다.
struct PrayedCountrySortMenu: View {
    @Binding var selection: PrayedCountrySort

    @Environment(\.theme) private var theme

    var body: some View {
        Menu {
            Picker(String(localized: "정렬", bundle: .localizedModule), selection: $selection) {
                ForEach(PrayedCountrySort.allCases, id: \.self) { sort in
                    Text(sort.title).tag(sort)
                }
            }
        } label: {
            HStack(spacing: theme.spacing(\.xs)) {
                Text(selection.title)
                Image(.expand)
                    .appIcon(\.xs, weight: .bold)
                    .accessibilityHidden(true)
            }
            .appText(\.bodySmall, color: \.textSecondary)
            .fontWeight(.bold)
            .frame(minHeight: theme.metrics.minimumHitTarget)
            .contentShape(Rectangle())
        }
        .padding(.vertical, -Layout.outset)
        .accessibilityLabel(String(localized: "정렬", bundle: .localizedModule))
        .accessibilityValue(selection.title)
    }
}

private enum Layout {
    /// 터치 영역을 44pt 로 두되 줄 높이는 늘리지 않는다.
    static let outset: CGFloat = 8
}

#Preview {
    @Previewable @State var selection = PrayedCountrySort.recent
    PrayedCountrySortMenu(selection: $selection)
        .appPreview()
}
