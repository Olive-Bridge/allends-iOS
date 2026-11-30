//
//  AppPreferencesControlling.swift
//  Domain
//

import Observation

/// 앱 전체가 함께 보는 사용자 설정(화면 모드·글자 크기·앱 언어).
///
/// 앱 루트가 이 값으로 다시 그리므로 메인 액터에서만 읽고 바꾼다. 구현은 App 의 `AppPreferences` 다.
/// 피처 화면은 이 값의 관찰 추적으로 다시 그리므로 구현은 `Observable` 이어야 한다.
/// 바꾸면 곧바로 저장한다. 실패는 구현이 보고하고, 화면은 바꾼 값을 그대로 쓴다.
@MainActor
public protocol AppPreferencesControlling: AnyObject, Observable {
    var appearance: AppearanceMode { get }
    var textSize: AppTextSize { get }
    var language: AppLanguage { get }
    func setAppearance(_ appearance: AppearanceMode)
    /// 앱 글자 크기를 바꾼다. 앱 루트가 바로 이 크기로 다시 그린다.
    func setTextSize(_ textSize: AppTextSize)
    /// 앱 언어를 바꾼다. 서버 데이터·국가명·정렬은 바로, 화면 문구는 다음 실행부터 이 언어를 따른다.
    func setLanguage(_ language: AppLanguage)
}
