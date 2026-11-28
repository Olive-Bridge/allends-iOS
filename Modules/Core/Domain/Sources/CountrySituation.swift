//
//  CountrySituation.swift
//  Domain
//

/// "나라 상황"의 한 꼭지. 굵은 소제목과 본문 문단으로 이루어진다.
public struct CountrySituation: Sendable, Hashable {
    public let title: String
    public let paragraphs: [String]

    public init(title: String, paragraphs: [String]) {
        self.title = title
        self.paragraphs = paragraphs
    }
}
