//
//  WorldScreenMargin.swift
//  World
//

import DesignSystem
import SwiftUI

/// 세계 목록의 화면 좌우 여백. 다른 탭의 `appScreenPadding()` 과 같은 값이다.
///
/// 목록은 `List` 라 내용에 `appScreenPadding()` 을 걸 수 없어 행 여백으로 옮긴다.
@MainActor @propertyWrapper
struct WorldScreenMargin: DynamicProperty {
    @Environment(\.theme) private var theme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var wrappedValue: CGFloat {
        theme.metrics.spacing.screenHorizontal(for: horizontalSizeClass)
    }
}
