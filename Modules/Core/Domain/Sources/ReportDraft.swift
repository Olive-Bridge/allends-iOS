//
//  ReportDraft.swift
//  Domain
//

import Foundation

/// 사용자가 쓴 오류 신고. 내용은 서버와 같은 규칙으로 정리해 둔다.
///
/// 서버(`ReportIn.body`)처럼 CR·CRLF 를 줄바꿈으로, 탭을 공백으로 바꾸고 앞뒤 공백을 뺀다.
/// 서버가 거절하는 제어 문자(줄바꿈 제외)는 지운다.
/// 길이도 서버(Python `len`)와 같게 유니코드 스칼라 수로 센다.
public struct ReportDraft: Equatable, Sendable {
    /// 내용 길이 범위(정리한 뒤).
    public static let bodyLengthRange = 10 ... 1000

    public let category: ReportCategory
    /// 잘못된 정보일 때만 값이 있다. 다른 종류로 만들면 버린다.
    public let iso2: String?
    /// 정리한 내용.
    public let body: String

    public init(category: ReportCategory, iso2: String?, body: String) {
        self.category = category
        self.iso2 = category == .wrongInfo ? iso2 : nil
        self.body = Self.normalized(body)
    }

    /// 정리한 내용의 글자 수.
    public var bodyLength: Int {
        Self.length(of: body)
    }

    /// 앱이 보낼 수 있는 내용인지. 서버가 더 거절할 수 있다(`ReportError.invalid`).
    public var isValid: Bool {
        Self.bodyLengthRange.contains(bodyLength)
    }

    /// 입력 중인 글을 서버와 같은 규칙으로 정리했을 때의 글자 수. 화면의 남은 글자 수에 쓴다.
    public static func length(ofInput text: String) -> Int {
        length(of: normalized(text))
    }

    private static func length(of text: String) -> Int {
        text.unicodeScalars.count
    }

    private static func normalized(_ text: String) -> String {
        let replaced = text
            .replacingOccurrences(of: Separator.crlf, with: Separator.lineFeed)
            .replacingOccurrences(of: Separator.carriageReturn, with: Separator.lineFeed)
            .replacingOccurrences(of: Separator.tab, with: Separator.space)
        // 서버는 줄바꿈 말고는 제어 문자(Cc)를 거절한다. 붙여 넣은 글의 폼피드·NEL 처럼 보이지 않는 글자라 지운다.
        let scalars = replaced.unicodeScalars.filter { scalar in
            scalar == Separator.lineFeedScalar || scalar.properties.generalCategory != .control
        }
        return String(String.UnicodeScalarView(scalars)).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private enum Separator {
    static let crlf = "\r\n"
    static let carriageReturn = "\r"
    static let lineFeed = "\n"
    static let lineFeedScalar: Unicode.Scalar = "\n"
    static let tab = "\t"
    static let space = " "
}
