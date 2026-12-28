//
//  PrayedProgressStyle.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 시안의 8pt 진행 막대. 홈은 `controlTrack`, 채움은 `accent`.
struct PrayedProgressStyle: ProgressViewStyle {
    @Environment(\.theme) private var theme

    func makeBody(configuration: Configuration) -> some View {
        GeometryReader { proxy in
            Capsule()
                .fill(theme.colors.controlTrack)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(theme.colors.accent)
                        .frame(width: proxy.size.width * (configuration.fractionCompleted ?? 0))
                }
        }
        .frame(height: Layout.barHeight)
    }
}

private enum Layout {
    static let barHeight: CGFloat = 8
}
