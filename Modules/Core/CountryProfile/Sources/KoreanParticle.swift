//
//  KoreanParticle.swift
//  CountryProfile
//

/// 한국어 조사 선택. "대한민국을" / "미얀마를" 처럼 앞말의 받침으로 고른다.
enum KoreanParticle {
    /// 마지막 글자가 받침 있는 한글 음절이면 true. 한글이 아니면 false.
    static func hasFinalConsonant(_ word: String) -> Bool {
        guard let last = word.unicodeScalars.last?.value,
              (syllableFirst ... syllableLast).contains(last)
        else { return false }
        return !(last - syllableFirst).isMultiple(of: finalConsonantCount)
    }

    private static let syllableFirst: UInt32 = 0xAC00
    private static let syllableLast: UInt32 = 0xD7A3
    /// 종성 없음 1개 + 종성 27개.
    private static let finalConsonantCount: UInt32 = 28
}
