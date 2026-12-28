//
//  IndexKey.swift
//  World
//

import CountryProfile
import Foundation

/// 국가 목록의 색인 키. 한국어는 초성(쌍자음은 기본 자음으로 합침), 다른 언어는 첫 글자 대문자다.
///
/// 중국어(간체·번체) 국가명은 한자라 병음으로 바꾼 첫 글자를 쓴다. 색인 바는 병음이 시작할 수 없는 I·U·V 를 뺀 23자다.
enum IndexKey {
    /// 첫 글자를 만들 수 없을 때(빈 문자열, 숫자 등)의 키.
    static let fallback = "#"

    /// 한국어 색인 14개.
    static let koreanKeys = ["ㄱ", "ㄴ", "ㄷ", "ㄹ", "ㅁ", "ㅂ", "ㅅ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]

    /// 라틴 문자 색인 26개.
    static let latinKeys = (UInt8(ascii: "A") ... UInt8(ascii: "Z")).map { String(UnicodeScalar($0)) }

    /// 중국어 색인 23개. 병음 음절은 I·U·V 로 시작하지 않는다.
    static let chineseKeys = latinKeys.filter { !["I", "U", "V"].contains($0) }

    /// 이름의 색인 키.
    static func key(for name: String) -> String {
        guard let first = name.unicodeScalars.first else { return fallback }
        if (syllableFirst ... syllableLast).contains(first.value) {
            let initial = Int((first.value - syllableFirst) / syllablesPerInitial)
            let consonant = initials[initial]
            return doubleToBase[consonant] ?? consonant
        }
        let head = name.first.flatMap(CountryNameCollation.romanizedHead) ?? String(first)
        let folded = head
            .folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: nil)
            .uppercased()
        guard let letter = folded.first, letter.isLetter else { return fallback }
        return String(letter)
    }

    /// 화면 언어에 맞는 색인 목록.
    static func keys(for locale: Locale) -> [String] {
        switch locale.language.languageCode {
        case .korean: koreanKeys
        case .chinese: chineseKeys
        default: latinKeys
        }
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
