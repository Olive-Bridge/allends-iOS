//
//  ServerValueParser.swift
//  Data
//

import Foundation

/// 서버가 문자열로 보내는 값(비율, 주소)을 해석한다. 매핑이 실패를 기능별 에러(`.invalidData`)로 바꾼다.
enum ServerValueParser {
    /// 서버 Decimal 문자열(예: `"12.34"`, `"-0.5"`). 지수 표기·공백·로케일 구분자는 받지 않는다.
    static func decimal(_ string: String) -> Decimal? {
        let body = string.hasPrefix(Grammar.minus) ? string.dropFirst() : Substring(string)
        let pieces = body.split(separator: Grammar.point, maxSplits: 1, omittingEmptySubsequences: false)
        guard
            !body.isEmpty,
            pieces.allSatisfy({ !$0.isEmpty && $0.allSatisfy { Grammar.digits.contains($0) } })
        else {
            return nil
        }
        return Decimal(string: string, locale: Grammar.posix)
    }

    /// 절대 주소. 스킴이 없으면 `nil`.
    static func url(_ string: String) -> URL? {
        guard let url = URL(string: string), url.scheme != nil, url.host != nil else {
            return nil
        }
        return url
    }
}

private enum Grammar {
    static let minus = "-"
    static let point: Character = "."
    static let digits = Set("0123456789")
    static let posix = Locale(identifier: "en_US_POSIX")
}
