//
//  SnapshotKey.swift
//  Data
//

import Domain

/// 저장본 키 이름. `FileSnapshotStore` 가 파일 이름으로 쓰므로 `[A-Za-z0-9_-]` 만 쓴다.
///
/// 저장 형식(DTO)을 바꾸면 접두사에 버전을 붙여(예: `country_v2_`) 옛 저장본과 섞이지 않게 한다.
/// 옛 저장본은 해석 실패로 보고되고 `SnapshotCleaner` 가 지운다.
enum SnapshotKey {
    static let todayPrefix = "today_"
    static let countryDetailPrefix = "country_"
    static let countryList = "country-list"
    static let world = "world"
    static let config = "config"

    static func today(_ date: LocalDate) -> String {
        todayPrefix + date.string
    }

    /// 나라 상세 키. iso2 에 영숫자 밖의 문자가 있으면 `nil`(저장하지 않는다).
    ///
    /// iso2 는 받은 그대로 서버에 보낸다(형식 검증은 딥링크 작업이 맡는다). 키는 파일 이름이라 따로 거른다.
    static func countryDetail(iso2: String, language: AppLanguage) -> String? {
        guard !iso2.isEmpty, iso2.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else {
            return nil
        }
        let lang = language.rawValue.replacingOccurrences(of: Separator.language, with: Separator.key)
        return countryDetailPrefix + iso2 + Separator.key + lang
    }

    /// `today_<yyyy-MM-dd>` 키의 날짜. 형식이 다르면 `nil`.
    static func todayDate(from key: String) -> LocalDate? {
        guard key.hasPrefix(todayPrefix) else {
            return nil
        }
        return LocalDate(string: String(key.dropFirst(todayPrefix.count)))
    }
}

private enum Separator {
    static let language = "-"
    static let key = "_"
}
