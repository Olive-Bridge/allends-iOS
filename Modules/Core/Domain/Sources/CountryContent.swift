//
//  CountryContent.swift
//  Domain
//

/// 나라 본문과 기도제목.
public struct CountryContent: Hashable, Sendable {
    /// 실제 언어. 요청한 언어의 글이 없으면 영어로 대신 내려오므로 요청과 다를 수 있다.
    public let language: AppLanguage
    public let body: String
    public let prayers: [String]
    public let writtenOn: LocalDate
    /// 검토한 날. 아직 검토하지 않았으면 `nil`.
    public let reviewedOn: LocalDate?

    public init(language: AppLanguage, body: String, prayers: [String], writtenOn: LocalDate, reviewedOn: LocalDate?) {
        self.language = language
        self.body = body
        self.prayers = prayers
        self.writtenOn = writtenOn
        self.reviewedOn = reviewedOn
    }
}
