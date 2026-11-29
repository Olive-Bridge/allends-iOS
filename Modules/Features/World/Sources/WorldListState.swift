//
//  WorldListState.swift
//  World
//

import Foundation

/// 세계 목록의 상태 판정. 화면 밖에서 경계값을 테스트하려고 순수 함수로 둔다.
enum WorldListState {
    /// 순서를 바꿀 수 있는 최소 고정 수.
    static let minimumReorderCount = 2

    /// 편집 중이고 보이는 고정 나라가 2개 이상일 때만 순서를 바꾼다.
    ///
    /// 대륙 탭이나 검색으로 고정 나라가 1개 이하만 보이면 '완료' 버튼이 사라지므로 편집 모드도 함께 끈다.
    static func isReordering(isEditing: Bool, visiblePinnedCount: Int) -> Bool {
        isEditing && visiblePinnedCount >= minimumReorderCount
    }

    /// 앞뒤 공백을 지운 검색어. 공백뿐이면 빈 문자열이다.
    static func searchTerm(_ query: String) -> String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 검색 중인지. 공백만 넣은 검색어는 검색으로 보지 않는다.
    static func isSearching(_ query: String) -> Bool {
        !searchTerm(query).isEmpty
    }

    /// 국가명이 검색어를 담는지. 대소문자와 악센트를 가리지 않는다(fr 의 "egypte" 로 "Égypte" 를 찾는다).
    /// - Parameter term: `searchTerm(_:)` 을 거친 검색어. 비어 있으면 모두 맞는다.
    static func matches(name: String, term: String, locale: Locale) -> Bool {
        term.isEmpty || name.range(of: term, options: [.caseInsensitive, .diacriticInsensitive], locale: locale) != nil
    }
}
