//
//  DailyContentPreparing.swift
//  Domain
//

/// 오늘·내일의 나라와 그 상세를 미리 받아 두고 오래된 저장본을 지운다.
///
/// 앱이 활성화될 때 뒤에서 부른다. 화면은 결과를 기다리지 않고 Repository 의 `cached…` 로 읽는다.
/// 실패는 구현이 보고하고 삼킨다(다음 활성화 때 다시 한다).
public protocol DailyContentPreparing: Sendable {
    func prepare(language: AppLanguage) async
}
