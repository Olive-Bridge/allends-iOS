//
//  AppTextSizeModifier.swift
//  DesignSystem
//

import SwiftUI

public extension EnvironmentValues {
    /// 앱 안에서 고른 글자 크기. `nil` 이면 기기 설정을 따른다.
    ///
    /// 시트·풀스크린 커버는 새 호스팅 컨트롤러가 기기의 글자 크기로 다시 채우므로
    /// `.dynamicTypeSize(_:)` 를 물려받지 못한다. 이 값은 물려받으므로 모달 내용이 다시 건다(`inheritsAppTextSize()`).
    @Entry var appTextSizeOverride: DynamicTypeSize?
}

/// 고른 글자 크기를 하위 화면 전체에 건다.
///
/// 고르지 않았을 때(`nil`)도 모디파이어를 빼지 않고 전 범위를 건다. 분기로 빼면 `시스템` 과 다른 칸을 오갈 때
/// 하위 뷰 트리의 구조가 바뀌어 모든 화면의 `@State` 가 초기화된다.
private struct AppTextSizeModifier: ViewModifier {
    let size: DynamicTypeSize?

    func body(content: Content) -> some View {
        content
            .environment(\.appTextSizeOverride, size)
            .dynamicTypeSize(AppTextSizeRange.range(for: size))
    }
}

/// 위에서 고른 글자 크기를 모달 내용에 다시 건다.
private struct InheritedAppTextSizeModifier: ViewModifier {
    @Environment(\.appTextSizeOverride) private var size

    func body(content: Content) -> some View {
        content.dynamicTypeSize(AppTextSizeRange.range(for: size))
    }
}

/// 고른 글자 크기를 `.dynamicTypeSize(_:)` 에 넘길 범위로 바꾼다.
enum AppTextSizeRange {
    /// 고른 크기 하나로 고정한다. `nil` 이면 전 범위라 기기 설정(접근성 크기 포함)을 그대로 따른다.
    static func range(for size: DynamicTypeSize?) -> ClosedRange<DynamicTypeSize> {
        size.map { $0 ... $0 } ?? (DynamicTypeSize.xSmall ... DynamicTypeSize.accessibility5)
    }
}

public extension View {
    /// 앱 루트에 고른 글자 크기를 건다. `nil` 이면 기기 설정(접근성 크기 포함)을 따른다.
    func appTextSize(_ size: DynamicTypeSize?) -> some View {
        modifier(AppTextSizeModifier(size: size))
    }

    /// 시트·풀스크린 커버의 내용에 건다. 앱 루트에서 고른 글자 크기를 모달 안에도 적용한다.
    func inheritsAppTextSize() -> some View {
        modifier(InheritedAppTextSizeModifier())
    }
}
