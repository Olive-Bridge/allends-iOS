//
//  CountryMap.swift
//  Domain
//

import Foundation

/// 지도 이미지 주소. 배경(주변 땅) 위에 강조(해당 나라) 레이어를 겹친다.
public struct CountryMap: Hashable, Sendable {
    public let base: [ImageScale: URL]
    public let highlight: [ImageScale: URL]

    public init(base: [ImageScale: URL], highlight: [ImageScale: URL]) {
        self.base = base
        self.highlight = highlight
    }
}
