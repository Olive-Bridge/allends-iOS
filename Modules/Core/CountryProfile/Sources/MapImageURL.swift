//
//  MapImageURL.swift
//  CountryProfile
//

import CoreGraphics
import Domain
import Foundation

/// 화면 배율에 맞는 지도 이미지 주소 고르기.
nonisolated enum MapImageURL {
    /// 3배 화면은 3x, 그 밖은 2x 를 먼저 쓰고, 없으면 다른 배율로 대신한다.
    static func preferred(_ urls: [ImageScale: URL], scale: CGFloat) -> URL? {
        let order: [ImageScale] = scale >= tripleScale ? [.x3, .x2] : [.x2, .x3]
        return order.lazy.compactMap { urls[$0] }.first
    }

    private static let tripleScale: CGFloat = 3
}
