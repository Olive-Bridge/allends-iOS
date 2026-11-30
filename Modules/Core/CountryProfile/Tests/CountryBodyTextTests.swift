//
//  CountryBodyTextTests.swift
//  CountryProfileTests
//

@testable import CountryProfile
import Domain
import SwiftUI
import Testing

@Suite("CountryBodyText")
struct CountryBodyTextTests {
    private typealias Segment = CountryBodyText.Segment

    @Test("굵게와 줄바꿈을 해석한다")
    func segments_굵게와줄바꿈_서식반영() {
        let segments = CountryBodyText.segments("<b>제목</b><br>본문")

        #expect(segments == [
            Segment(text: "제목", isBold: true, isAccent: false),
            Segment(text: "\n본문", isBold: false, isAccent: false),
        ])
    }

    @Test("accent 클래스 span 만 강조색이다")
    func segments_강조span_강조() {
        let segments = CountryBodyText.segments(#"가<span class="accent">나</span><span>다</span>"#)

        #expect(segments == [
            Segment(text: "가", isBold: false, isAccent: false),
            Segment(text: "나", isBold: false, isAccent: true),
            Segment(text: "다", isBold: false, isAccent: false),
        ])
    }

    @Test("허용하지 않는 태그는 지운다")
    func segments_다른태그_지움() {
        let segments = CountryBodyText.segments("<i>A</i> B<br/>")

        #expect(segments == [Segment(text: "A B\n", isBold: false, isAccent: false)])
    }

    @Test("문자 참조는 관리자 미리보기처럼 글자 그대로 둔다")
    func segments_문자참조_그대로() {
        let segments = CountryBodyText.segments("R&amp;D&nbsp;")

        #expect(segments == [Segment(text: "R&amp;D&nbsp;", isBold: false, isAccent: false)])
    }

    @Test("닫히지 않은 꺾쇠는 글자로 남긴다")
    func segments_닫히지않은꺾쇠_글자() {
        #expect(CountryBodyText.segments("3 < 5") == [Segment(text: "3 < 5", isBold: false, isAccent: false)])
    }

    @Test(
        "글의 실제 언어를 모든 글자에 넣는다",
        arguments: [AppLanguage.english, .simplifiedChinese, .traditionalChinese]
    )
    func attributed_언어_모든글자(language: AppLanguage) {
        let text = CountryBodyText.attributed("<b>Now</b><br>body", language: language, accent: .blue)

        #expect(text.runs.allSatisfy { $0.languageIdentifier == language.rawValue })
    }
}
