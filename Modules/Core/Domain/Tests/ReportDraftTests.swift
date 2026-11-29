//
//  ReportDraftTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("ReportDraft")
struct ReportDraftTests {
    @Test("정리한 내용 길이 경계", arguments: [(9, false), (10, true), (1000, true), (1001, false)])
    func isValid_lengthBoundary(length: Int, expected: Bool) {
        let draft = ReportDraft(category: .appProblem, iso2: nil, body: String(repeating: "가", count: length))

        #expect(draft.isValid == expected)
    }

    @Test("공백만 있으면 0자이고 보낼 수 없다")
    func init_whitespaceOnly_isEmpty() {
        let draft = ReportDraft(category: .appProblem, iso2: nil, body: " \n\t  \r\n ")

        #expect(draft.bodyLength == 0)
        #expect(!draft.isValid)
    }

    @Test("앞뒤 공백은 세지 않는다")
    func init_surroundingWhitespace_isTrimmed() {
        let draft = ReportDraft(category: .appProblem, iso2: nil, body: "   가나다라마바사아자차   ")

        #expect(draft.body == "가나다라마바사아자차")
        #expect(draft.isValid)
    }

    @Test("CRLF·CR 은 줄바꿈, 탭은 공백으로 바꾼다")
    func init_lineBreaksAndTabs_areNormalized() {
        let draft = ReportDraft(category: .appProblem, iso2: nil, body: "가\r\n나\r다\t라")

        #expect(draft.body == "가\n나\n다 라")
    }

    @Test("줄바꿈 말고 제어 문자는 지운다(폼피드·세로 탭·NEL·NUL)")
    func init_controlCharacters_areRemoved() {
        let draft = ReportDraft(category: .appProblem, iso2: nil, body: "가\u{0C}나\u{0B}다\u{85}라\u{00}\n마")

        #expect(draft.body == "가나다라\n마")
    }

    @Test("잘못된 정보가 아니면 나라를 버린다")
    func init_appProblem_dropsCountry() {
        let draft = ReportDraft(category: .appProblem, iso2: "KR", body: "")

        #expect(draft.iso2 == nil)
    }

    @Test("입력 중인 글의 길이는 정리한 뒤로 센다")
    func lengthOfInput_countsNormalized() {
        #expect(ReportDraft.length(ofInput: "  가나\r\n다  ") == 4)
    }
}
