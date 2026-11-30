//
//  AppTextSize+DynamicTypeSize.swift
//  AllEnds
//

import Domain
import SwiftUI

extension AppTextSize {
    /// 앱 루트에 고정할 글자 크기. `nil` 이면 고정하지 않고 전 범위를 걸어 기기 설정(접근성 크기 포함)을 따른다.
    ///
    /// `standard` 는 시스템 기본 크기(`.large`)라 디자인 토큰의 크기 그대로 그린다.
    /// 앱에서 고르는 크기는 일반 단계까지라 접근성 배치 분기는 켜지지 않는다.
    var dynamicTypeSize: DynamicTypeSize? {
        switch self {
        case .system: nil
        case .small: .small
        case .standard: .large
        case .large: .xxLarge
        }
    }
}
