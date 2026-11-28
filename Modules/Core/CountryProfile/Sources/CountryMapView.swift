//
//  CountryMapView.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 바다색 바탕 위에 땅(배경 레이어)과 해당 국가(강조 레이어)를 겹친 3:2 지도.
///
/// 두 이미지는 알파 마스크라 템플릿으로 그려 색을 입힌다. 주소가 없으면 바다색만 보인다.
struct CountryMapView: View {
    let baseURL: URL?
    let highlightURL: URL?

    @Environment(\.theme) private var theme

    var body: some View {
        theme.colors.mapSea
            .aspectRatio(Layout.aspectWidth / Layout.aspectHeight, contentMode: .fit)
            .overlay { layer(url: baseURL, color: theme.colors.mapLand) }
            .overlay { layer(url: highlightURL, color: theme.colors.accent) }
            .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
            .accessibilityHidden(true)
    }

    private func layer(url: URL?, color: Color) -> some View {
        AsyncImage(url: url) { phase in
            phase.image?
                .renderingMode(.template)
                .resizable()
                .scaledToFill()
                .foregroundStyle(color)
        }
    }
}

private enum Layout {
    static let aspectWidth: CGFloat = 3
    static let aspectHeight: CGFloat = 2
    static let cornerRadius: CGFloat = 10
}

#Preview {
    CountryMapView(baseURL: nil, highlightURL: nil)
        .frame(width: 141)
        .appPreview()
}
