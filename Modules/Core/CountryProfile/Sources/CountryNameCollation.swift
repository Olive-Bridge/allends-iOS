//
//  CountryNameCollation.swift
//  CountryProfile
//

import Foundation

/// 나라 이름의 정렬 규칙. 세계 탭과 나라별 기도가 같은 순서로 보이게 함께 쓴다.
public nonisolated enum CountryNameCollation {
    /// 정렬에 쓸 이름. 중국어 화면은 병음으로 바꾼다.
    ///
    /// 번체(대만)의 기본 정렬은 획순이라 그대로 두면 병음 색인과 순서가 맞지 않는다.
    /// 변환이 비싸므로 나라마다 한 번만 구해 `isOrdered(_:before:locale:)` 에 넘긴다.
    public static func sortName(for name: String, locale: Locale) -> String {
        locale.language.languageCode == .chinese ? romanized(name) : name
    }

    /// `sortName(for:locale:)` 으로 구한 두 이름의 순서.
    public static func isOrdered(_ lhs: String, before rhs: String, locale: Locale) -> Bool {
        lhs.compare(rhs, options: [.caseInsensitive, .numeric], locale: locale) == .orderedAscending
    }

    /// 한자로 시작하는 이름을 성조 없는 병음으로 바꾼다. 그 밖의 이름은 그대로다.
    public static func romanized(_ name: String) -> String {
        guard let first = name.first, let head = romanizedHead(first) else { return name }
        return (head + " " + transliterated(String(name.dropFirst())))
            .folding(options: .diacriticInsensitive, locale: nil)
    }

    /// 한자 한 글자의 병음. 한자가 아니면 `nil` 이다.
    public static func romanizedHead(_ character: Character) -> String? {
        guard character.unicodeScalars.first?.properties.isIdeographic == true else { return nil }
        return firstCharacterReadings[character] ?? transliterated(String(character))
    }

    private static func transliterated(_ text: String) -> String {
        text.applyingTransform(.mandarinToLatin, reverse: false) ?? text
    }

    /// 변환기가 흔한 독음을 고르지만 국가명에서는 다르게 읽는 첫 글자.
    private static let firstCharacterReadings: [Character: String] = [
        // 秘鲁·秘魯(페루)는 bì 로 읽는다. 변환기는 mì 를 돌려준다.
        "秘": "bi",
    ]
}
