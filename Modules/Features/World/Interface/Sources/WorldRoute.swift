//
//  WorldRoute.swift
//  WorldInterface
//

import Navigation

/// World 가 제공하는 화면들.
///
/// 국가 상세는 세계 탭 목록과 나의 기도 탭의 '기도한 나라'에서 함께 연다.
/// 다른 피처도 이 값을 `Routing.push` 하면 되고, 값을 실제 화면으로 바꾸는 것은 App 이다.
public enum WorldRoute: Route {
    /// 국가 상세. 오늘의 나라와 같은 10개 항목을 보여 준다.
    /// - Parameter iso2: 대문자 ISO 3166-1 alpha-2 코드(예: `KR`). 서버의 모든 나라 데이터가 이 값으로 연결된다.
    case country(iso2: String)
}
