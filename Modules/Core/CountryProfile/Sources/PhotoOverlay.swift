//
//  PhotoOverlay.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 대표 사진 위에 올리는 요소가 함께 쓰는 값.
enum PhotoOverlay {
    /// 바탕의 불투명도. 밝은 사진과 어두운 사진 모두에서 글자와 아이콘이 읽히는 값이다.
    static let backgroundOpacity: Double = 0.9
}

public extension View {
    /// 사진 위에 겹치는 툴바 아이콘. iOS 26 부터는 시스템이 유리 바탕을 깔아 주고,
    /// 그 전에는 바탕이 없어 사진에 묻히므로 원형 바탕을 깐다.
    @ViewBuilder
    func photoToolbarIcon() -> some View {
        if #available(iOS 26.0, *) {
            self
        } else {
            modifier(PhotoToolbarIconModifier())
        }
    }
}

private struct PhotoToolbarIconModifier: ViewModifier {
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        content
            .appIcon(\.sm, weight: .semibold)
            .padding(theme.spacing(\.sm))
            .background(theme.colors.surface.opacity(PhotoOverlay.backgroundOpacity), in: Circle())
            .appMinimumHitTarget()
    }
}
