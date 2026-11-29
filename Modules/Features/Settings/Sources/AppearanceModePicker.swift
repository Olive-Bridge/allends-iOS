//
//  AppearanceModePicker.swift
//  Settings
//

import DesignSystem
import Domain
import SwiftUI

/// 화면 모드 3분할 세그먼트. 홈 위에 고른 칸만 표면색이다.
struct AppearanceModePicker: View {
    @Binding var selection: AppearanceMode

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing(\.xs)) {
            ForEach(AppearanceMode.allCases, id: \.self) { mode in
                let isSelected = mode == selection
                Button {
                    withAnimation(.app(theme.metrics.duration.fast)) { selection = mode }
                } label: {
                    Text(mode.title)
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(isSelected ? .bold : .medium)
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
}

#Preview {
    @Previewable @State var mode = AppearanceMode.system
    AppearanceModePicker(selection: $mode)
        .appPreview()
}
