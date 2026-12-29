//
//  CountryShareButton.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 나라의 웹 주소를 시스템 공유 시트로 보내는 버튼. 오늘 탭은 사진 위에, 국가 상세는 툴바에 둔다.
///
/// 어느 나라를 공유했는지는 로그나 분석에 남기지 않는다.
public struct CountryShareButton: View {
    public enum Placement {
        /// 사진 위에 직접 올린다. 사진 밝기와 상관없이 보이도록 원형 바탕을 깐다.
        case photo
        /// 내비게이션 바. 시스템 툴바 버튼 모양을 따른다.
        case toolbar
    }

    public init(iso2: String, placement: Placement) {
        self.iso2 = iso2
        self.placement = placement
    }

    private let iso2: String
    private let placement: Placement

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale

    public var body: some View {
        if let url = CountryShareLink.url(iso2: iso2, language: Self.language(for: locale)) {
            switch placement {
            case .photo:
                ShareLink(item: url) { photoLabel }
                    .buttonStyle(.plain)
            case .toolbar:
                ShareLink(item: url) {
                    Image(.share)
                        .accessibilityLabel(title)
                        .photoToolbarIcon()
                }
            }
        }
    }

    private var title: String {
        String(localized: "공유", bundle: .localizedModule)
    }

    /// 보이는 원은 캡슐과 어울리게 작게, 터치 영역은 44pt 로 둔다. 원은 화면 오른쪽 여백에 맞춘다.
    private var photoLabel: some View {
        let target = theme.metrics.minimumHitTarget
        return Image(.share)
            .accessibilityLabel(title)
            .appIcon(\.sm, weight: .semibold)
            .appForeground(\.textPrimary)
            .padding(theme.spacing(\.sm))
            .background(theme.colors.surface.opacity(PhotoOverlay.backgroundOpacity), in: Circle())
            .frame(minWidth: target, minHeight: target, alignment: .trailing)
            .contentShape(Rectangle())
    }

    /// 화면의 로케일(앱 루트가 앱 언어로 정한다)에 맞는 앱 언어.
    nonisolated static func language(for locale: Locale) -> AppLanguage {
        AppLanguage.resolve(preferredLanguages: [locale.identifier(.bcp47)])
    }
}

#if DEBUG
    #Preview {
        CountryShareButton(iso2: CountryDetail.sample.iso2, placement: .photo)
            .appPreview()
    }
#endif
