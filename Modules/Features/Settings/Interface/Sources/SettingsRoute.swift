//
//  SettingsRoute.swift
//  SettingsInterface
//

import Navigation

/// Settings 가 제공하는 화면들.
///
/// Settings 의 화면으로 가려면 이 값을 `Routing.push` 한다. 값을 실제 화면으로 바꾸는 것은 App 이다.
public enum SettingsRoute: Route {
    /// 설정 탭 첫 화면.
    case main
    /// 앱 언어 선택.
    case language
    /// 오류 신고 작성.
    case report
    /// 개인정보 처리방침(앱 안 웹 화면).
    case privacyPolicy
}
