//
//  SettingsSegmentedPicker.swift
//  Settings
//

import DesignSystem
import Domain
import SwiftUI

/// 설정의 칸 나눔 세그먼트(화면 모드·글자 크기). 홈 위에 고른 칸만 표면색이다.
struct SettingsSegmentedPicker<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing(\.xs)) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(.app(theme.metrics.duration.fast)) { selection = option }
                } label: {
                    Text(title(option))
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(isSelected ? .bold : .medium)
                        // 칸이 좁아 접근성 크기에서 긴 문구("Système")가 단어 중간에서 줄바꿈되지 않게, 한 줄로 두고 줄인다.
                        .lineLimit(1)
                        .minimumScaleFactor(Layout.minimumTextScale)
                        .padding(.horizontal, theme.spacing(\.xxs))
                        .frame(maxWidth: .infinity, minHeight: Layout.segmentHeight)
                        .background(
                            isSelected ? theme.colors.surface : .clear,
                            in: RoundedRectangle(cornerRadius: Layout.segmentRadius, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(theme.spacing(\.xs))
        .background(
            theme.colors.controlTrack,
            in: RoundedRectangle(cornerRadius: Layout.trackRadius, style: .continuous)
        )
    }
}

private enum Layout {
    static let segmentHeight: CGFloat = 40
    static let segmentRadius: CGFloat = 9
    static let trackRadius: CGFloat = 12
    static let minimumTextScale: CGFloat = 0.6
}

#Preview {
    @Previewable @State var size = AppTextSize.system
    SettingsSegmentedPicker(options: AppTextSize.allCases, selection: $size, title: \.title)
        .appPreview()
}
