//
//  WorldListStateTests.swift
//  WorldTests
//

import Foundation
import Testing
@testable import World

@Suite("WorldListState")
struct WorldListStateTests {
    @Test("편집 중이고 보이는 고정 나라가 2개 이상이면 순서를 바꾼다")
    func isReordering_편집중2개_true() {
        #expect(WorldListState.isReordering(isEditing: true, visiblePinnedCount: 2))
    }

    @Test("보이는 고정 나라가 1개면 편집 중이어도 순서를 바꾸지 않는다")
    func isReordering_편집중1개_false() {
        #expect(!WorldListState.isReordering(isEditing: true, visiblePinnedCount: 1))
    }

    @Test("편집 중이 아니면 고정 나라가 많아도 순서를 바꾸지 않는다")
    func isReordering_편집아님_false() {
        #expect(!WorldListState.isReordering(isEditing: false, visiblePinnedCount: 3))
    }

    @Test("공백만 넣은 검색어는 검색이 아니다", arguments: ["", "  ", "\n"])
    func isSearching_공백뿐_false(query: String) {
        #expect(!WorldListState.isSearching(query))
    }

    @Test("글자가 있으면 검색 중이다", arguments: ["가", " 몽골 "])
    func isSearching_글자있음_true(query: String) {
        #expect(WorldListState.isSearching(query))
    }

    @Test("검색어는 앞뒤 공백을 지운다")
    func searchTerm_앞뒤공백_제거() {
        #expect(WorldListState.searchTerm(" 몽골 ") == "몽골")
    }

    @Test("검색은 악센트와 대소문자를 가리지 않는다", arguments: ["egypte", "ÉGYPTE", "gyp"])
    func matches_악센트대소문자무시_true(term: String) {
        #expect(WorldListState.matches(name: "Égypte", term: term, locale: Locale(identifier: "fr")))
    }

    @Test("검색어를 담지 않으면 맞지 않는다")
    func matches_다른이름_false() {
        #expect(!WorldListState.matches(name: "Égypte", term: "maroc", locale: Locale(identifier: "fr")))
    }
}
