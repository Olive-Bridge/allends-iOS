//
//  IndexKey.swift
//  World
//

import Foundation

/// 국가 목록의 색인 키. 한국어는 초성(쌍자음은 기본 자음으로 합침), 다른 언어는 첫 글자 대문자다.
enum IndexKey {
    /// 첫 글자를 만들 수 없을 때(빈 문자열, 숫자 등)의 키.
    static let fallback = "#"

    /// 한국어 색인 14개.
    static let koreanKeys = ["ㄱ", "ㄴ", "ㄷ", "ㄹ", "ㅁ", "ㅂ", "ㅅ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]

    /// 라틴 문자 색인 26개.
    static let latinKeys = (UInt8(ascii: "A") ... UInt8(ascii: "Z")).map { String(UnicodeScalar($0)) }

    /// 이름의 색인 키.
    static func key(for name: String) -> String {
        guard let first = name.unicodeScalars.first else { return fallback }
        if (syllableFirst ... syllableLast).contains(first.value) {
            let initial = Int((first.value - syllableFirst) / syllablesPerInitial)
            let consonant = initials[initial]
            return doubleToBase[consonant] ?? consonant
        }
        let folded = String(first)
            .folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: nil)
            .uppercased()
        guard let letter = folded.first, letter.isLetter else { return fallback }
        return String(letter)
    }

    /// 화면 언어에 맞는 색인 목록.
    static func keys(for locale: Locale) -> [String] {
        locale.language.languageCode == .korean ? koreanKeys : latinKeys
    }

    private static let syllableFirst: UInt32 = 0xAC00
    private static let syllableLast: UInt32 = 0xD7A3
    /// 중성 21 × 종성 28.
    private static let syllablesPerInitial: UInt32 = 588
    private static let initials = [
        "ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ",
        "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ",
    ]
    private static let doubleToBase = ["ㄲ": "ㄱ", "ㄸ": "ㄷ", "ㅃ": "ㅂ", "ㅆ": "ㅅ", "ㅉ": "ㅈ"]
}
