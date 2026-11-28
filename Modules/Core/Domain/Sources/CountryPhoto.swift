//
//  CountryPhoto.swift
//  Domain
//

import Foundation

/// 나라 대표 사진과 크레딧(Unsplash).
public struct CountryPhoto: Hashable, Sendable {
    public let url: URL
    public let width: Int
    public let height: Int
    public let photographerName: String
    public let photographerURL: URL
    /// 원본 사진 페이지.
    public let sourceURL: URL

    public init(url: URL, width: Int, height: Int, photographerName: String, photographerURL: URL, sourceURL: URL) {
        self.url = url
        self.width = width
        self.height = height
        self.photographerName = photographerName
        self.photographerURL = photographerURL
        self.sourceURL = sourceURL
    }
}
