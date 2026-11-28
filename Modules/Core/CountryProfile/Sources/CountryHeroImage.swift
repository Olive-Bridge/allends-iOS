//
//  CountryHeroImage.swift
//  CountryProfile
//

import DesignSystem
import SwiftUI

/// 화면 맨 위 16:9 대표 사진. 주소가 없거나 불러오지 못하면 자리표시를 보인다.
struct CountryHeroImage: View {
    let url: URL?

    @Environment(\.theme) private var theme

    var body: some View {
        Color.clear
            .aspectRatio(Layout.aspectWidth / Layout.aspectHeight, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .background {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        placeholder
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }

    private var placeholder: some View {
        ZStack {
            theme.colors.surfaceMuted
            Image(.photo)
                .appIcon(\.xl)
                .appForeground(\.textTertiary)
                .accessibilityHidden(true)
        }
    }
}

private enum Layout {
    static let aspectWidth: CGFloat = 16
    static let aspectHeight: CGFloat = 9
}

#Preview {
    CountryHeroImage(url: nil)
        .appPreview(padding: false)
}
