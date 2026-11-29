//
//  CountryBodyText.swift
//  CountryProfile
//

import Domain
import SwiftUI

/// 서버 본문·기도제목의 서식 해석.
///
/// 서버는 `<b>`, `<br>`, `<span class="accent">` 만 허용한다(기획서 "관리자 규칙"). 이 세 가지를 굵게·줄바꿈·강조색으로
/// 바꾸고, 그 밖의 태그는 글자 없이 지운다. `&amp;` 같은 문자 참조는 해석하지 않고 글자 그대로 둔다.
/// 관리자 미리보기(`Server/app/admin_ui/app.js` 의 `renderMarkup`)가 참조를 그대로 보여 주므로 앱도 같게 맞춘다.
nonisolated enum CountryBodyText {
    /// 같은 서식이 이어지는 글자 묶음.
    struct Segment: Equatable {
        var text: String
        var isBold: Bool
        var isAccent: Bool
    }

    static func segments(_ markup: String) -> [Segment] {
        var result: [Segment] = []
        var boldDepth = 0
        var accentDepth = 0
        var spanIsAccent: [Bool] = []
        var rest = Substring(markup)

        func append(_ text: String) {
            guard !text.isEmpty else { return }
            let isBold = boldDepth > 0
            let isAccent = accentDepth > 0
            if let last = result.last, last.isBold == isBold, last.isAccent == isAccent {
                result[result.count - 1].text += text
            } else {
                result.append(Segment(text: text, isBold: isBold, isAccent: isAccent))
            }
        }

        while let open = rest.firstIndex(of: "<") {
            append(String(rest[..<open]))
            guard let close = rest[open...].firstIndex(of: ">") else {
                // 닫히지 않은 꺾쇠는 글자로 둔다.
                append(String(rest[open...]))
                return result
            }
            let tag = rest[rest.index(after: open) ..< close]
                .trimmingCharacters(in: .whitespaces)
                .lowercased()
            switch tagName(tag) {
            case Tag.bold:
                boldDepth = max(0, boldDepth + (tag.hasPrefix("/") ? -1 : 1))
            case Tag.lineBreak:
                append("\n")
            case Tag.span where tag.hasPrefix("/"):
                if spanIsAccent.popLast() == true {
                    accentDepth = max(0, accentDepth - 1)
                }
            case Tag.span:
                let isAccent = tag.contains(Tag.accentClass)
                spanIsAccent.append(isAccent)
                if isAccent {
                    accentDepth += 1
                }
            default:
                break
            }
            rest = rest[rest.index(after: close)...]
        }
        append(String(rest))
        return result
    }

    /// 굵게는 `stronglyEmphasized`, 강조는 `accent` 색으로 칠한 글자.
    ///
    /// - Parameter language: 글이 실제로 쓰인 언어. 요청한 언어의 글이 없어 영어가 대신 오면 앱 언어와 다르다.
    ///   글자에 언어를 붙여 VoiceOver 가 앱 언어가 아니라 글의 언어로 읽게 한다.
    static func attributed(_ markup: String, language: AppLanguage, accent: Color) -> AttributedString {
        segments(markup).reduce(into: AttributedString()) { result, segment in
            var part = AttributedString(segment.text)
            part.languageIdentifier = language.rawValue
            if segment.isBold {
                part.inlinePresentationIntent = .stronglyEmphasized
            }
            if segment.isAccent {
                part.foregroundColor = accent
            }
            result += part
        }
    }

    /// `/b`, `br/`, `span class="accent"` 에서 이름만 꺼낸다.
    private static func tagName(_ tag: String) -> String {
        let trimmed = tag.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
        return String(trimmed.prefix(while: \.isLetter))
    }

    private enum Tag {
        static let bold = "b"
        static let lineBreak = "br"
        static let span = "span"
        static let accentClass = "accent"
    }
}
