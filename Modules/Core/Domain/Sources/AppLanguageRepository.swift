//
//  AppLanguageRepository.swift
//  Domain
//

/// 앱 언어를 읽고 바꾸는 단일 출처. 서버 요청의 `lang` 과 저장본 키가 이 값을 쓴다.
///
/// 사용자가 고른 언어가 없으면 기기 선호 언어로 정한다(`AppLanguage.resolve(preferredLanguages:)`).
public protocol AppLanguageRepository: Sendable {
    /// 지금 앱 언어. 실패하지 않는다(저장소 실패는 구현이 보고하고 기기 언어로 정한다).
    func currentLanguage() -> AppLanguage
    /// 사용자가 고른 언어를 저장한다.
    func setLanguage(_ language: AppLanguage)
}
