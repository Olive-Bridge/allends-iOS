//
//  AppLanguage.swift
//  Domain
//

/// 앱이 제공하는 7개 언어(기획서 "다국어"). 한국어가 원문이고 나머지는 번역이다.
///
/// 본문·기도제목·국가명이 모두 이 언어를 따른다. 서버 요청의 `lang` 값과 원시값이 같다.
/// 순서는 기획서 표의 순서다.
public enum AppLanguage: String, CaseIterable, Sendable {
    case korean = "ko"
    case english = "en"
    case spanish = "es"
    case portuguese = "pt"
    case simplifiedChinese = "zh-Hans"
    /// 대만 표기.
    case traditionalChinese = "zh-Hant"
    case french = "fr"

    /// 기기 언어가 7개 언어에 없을 때 쓰는 언어.
    public static let fallback: AppLanguage = .english
}
