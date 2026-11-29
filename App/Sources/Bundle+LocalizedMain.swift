//
//  Bundle+LocalizedMain.swift
//  AllEnds
//

import DesignSystem
import Foundation

extension Bundle {
    /// 앱 문구를 앱 안에서 고른 언어로 찾는 번들(`AppLocalization`). 앱의 문구는 기본 번들 대신 이것으로 만든다.
    nonisolated static var localizedMain: Bundle {
        AppLocalization.bundle(for: .main)
    }
}
