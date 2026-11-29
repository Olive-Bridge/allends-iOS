//
//  Bundle+LocalizedModule.swift
//  CountryProfile
//

import DesignSystem
import Foundation

extension Bundle {
    /// 이 모듈의 문구를 앱 안에서 고른 언어로 찾는 번들(`AppLocalization`). 문구는 `.module` 대신 이것으로 만든다.
    nonisolated static var localizedModule: Bundle {
        AppLocalization.bundle(for: .module)
    }
}
