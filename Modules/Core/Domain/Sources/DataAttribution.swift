//
//  DataAttribution.swift
//  Domain
//

import Foundation

/// 수치 출처 표기와 링크.
public struct DataAttribution: Hashable, Sendable {
    public let text: String
    public let url: URL

    public init(text: String, url: URL) {
        self.text = text
        self.url = url
    }
}
