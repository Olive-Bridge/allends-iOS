//
//  CountryProfileView.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 오늘의 나라와 국가 상세가 함께 쓰는 10개 항목 화면.
///
/// 사진이 화면 맨 위에 붙도록 위쪽 안전 영역을 무시한다. 기도 버튼은 내용을 다 읽은 뒤
/// 누르도록 화면에 고정하지 않고, 호출부가 `prayButton` 으로 넘겨 맨 아래(출처 아래)에 둔다.
public struct CountryProfileView<PrayButtonContent: View>: View {
    /// - Parameters:
    ///   - todayDate: 있으면 사진 위에 "오늘의 나라 · M월 d일" 캡슐을 보인다(오늘 탭 전용).
    ///   - showsShareButton: 사진 오른쪽 위에 공유 버튼을 올린다. 내비게이션 바가 없는 오늘 탭만 쓴다(국가 상세는 툴바에 둔다).
    ///   - prayButton: 맨 아래, 출처 아래에 둘 기도 버튼. 보통 `PrayButton`.
    public init(
        detail: CountryDetail,
        todayDate: Date?,
        showsShareButton: Bool = false,
        @ViewBuilder prayButton: () -> PrayButtonContent
    ) {
        self.detail = detail
        self.todayDate = todayDate
        self.showsShareButton = showsShareButton
        self.prayButton = prayButton()
    }

    private let detail: CountryDetail
    private let todayDate: Date?
    private let showsShareButton: Bool
    private let prayButton: PrayButtonContent

    @Environment(\.theme) private var theme
    @Environment(\.displayScale) private var displayScale
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var isShowingDefinition = false

    public var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero(topInset: proxy.safeAreaInsets.top)
                    VStack(alignment: .leading, spacing: 0) {
                        titleRow
                            .padding(.top, Layout.titleTop)
                        // 수치 원천과 서버 캐시가 모두 없으면 stats 가 nil 이다. 그때는 정보 카드를 빼고 본문만 보인다.
                        if let stats = detail.stats {
                            CountryInfoCard(stats: stats) { isShowingDefinition = true }
                                .padding(.top, theme.spacing(\.lg))
                        }
                        // 게시된 글이 없으면 content 가 nil 이다.
                        if let content = detail.content {
                            CountrySituationSection(markup: content.body, language: content.language)
                                .padding(.top, Layout.sectionTop)
                            PrayerTopicsList(topics: content.prayers, language: content.language)
                                .padding(.top, Layout.sectionTop)
                        }
                        CountrySourceFooter(
                            sources: detail.sources,
                            writtenOn: detail.content?.writtenOn,
                            showsAttribution: detail.stats != nil
                        )
                        // 출처 줄이 위아래 여백을 갖고 있어, 버튼 위에는 출처가 비었을 때를 위한 작은 여백만 둔다.
                        prayButton
                            .padding(.top, theme.spacing(\.xs))
                            .padding(.bottom, Layout.sectionTop)
                    }
                    .appScreenPadding()
                }
            }
            .ignoresSafeArea(.container, edges: .top)
        }
        .background(theme.colors.background.ignoresSafeArea())
        .appFittedSheet(isPresented: $isShowingDefinition) {
            UnreachedDefinitionView()
        }
    }

    /// 왼쪽에 국기·국가명·지역, 오른쪽에 작은 지도.
    private var titleRow: some View {
        HStack(spacing: theme.spacing(\.md)) {
            CountryTitleView(detail: detail)
            CountryMapView(
                baseURL: MapImageURL.preferred(detail.map.base, scale: displayScale),
                highlightURL: MapImageURL.preferred(detail.map.highlight, scale: displayScale)
            )
            .frame(width: Layout.mapWidth)
        }
    }

    private func hero(topInset: CGFloat) -> some View {
        CountryHeroImage(url: detail.photo?.url)
            .overlay(alignment: .top) {
                // 캡슐과 공유 버튼의 가운데 높이를 맞춘다. 줄 높이를 터치 영역(44pt)으로 고정해 버튼이 없어도 캡슐 자리가 같다.
                HStack(spacing: theme.spacing(\.sm)) {
                    if let todayDate {
                        todayBadge(date: todayDate)
                    }
                    Spacer(minLength: 0)
                    if showsShareButton {
                        CountryShareButton(iso2: detail.iso2, placement: .photo)
                    }
                }
                .frame(minHeight: theme.metrics.minimumHitTarget)
                .padding(.horizontal, theme.metrics.spacing.screenHorizontal(for: horizontalSizeClass))
                .padding(.top, topInset)
            }
    }

    private func todayBadge(date: Date) -> some View {
        let day = date.formatted(.dateTime.month().day().locale(AppLocalization.locale))
        return Text(String(localized: "오늘의 나라 · \(day)", bundle: .localizedModule))
            .appText(\.caption, color: \.textPrimary)
            .padding(.horizontal, theme.spacing(\.md))
            .padding(.vertical, Layout.badgeVerticalPadding)
            .background(theme.colors.surface.opacity(PhotoOverlay.backgroundOpacity), in: Capsule())
    }
}

private enum Layout {
    static let titleTop: CGFloat = 18
    static let sectionTop: CGFloat = 24
    static let mapWidth: CGFloat = 96
    static let badgeVerticalPadding: CGFloat = 6
}

#if DEBUG
    #Preview("라이트") {
        CountryProfileView(detail: .sample, todayDate: .now, showsShareButton: true) {
            PrayButton(countryName: CountryDetail.sample.displayName(locale: .current), isPrayed: false) {}
        }
        .appPreview(padding: false)
    }

    #Preview("다크") {
        CountryProfileView(detail: .sample, todayDate: nil) {
            PrayButton(countryName: CountryDetail.sample.displayName(locale: .current), isPrayed: true) {}
        }
        .appPreview(padding: false)
        .preferredColorScheme(.dark)
    }

    #Preview("수치 없음") {
        CountryProfileView(detail: CountryDetail.sample.replacing(stats: nil), todayDate: nil) { EmptyView() }
            .appPreview(padding: false)
    }

    #Preview("본문 없음") {
        CountryProfileView(detail: CountryDetail.sample.replacing(content: nil), todayDate: nil) { EmptyView() }
            .appPreview(padding: false)
    }
#endif

private extension CountryDetail {
    /// 미리보기용. `stats` 나 `content` 만 바꾼 사본.
    func replacing(stats: CountryStats?) -> CountryDetail {
        CountryDetail(
            iso2: iso2, m49Region: m49Region, m49Subregion: m49Subregion, stats: stats, content: content,
            sources: sources, photo: photo, map: map, attribution: attribution
        )
    }

    func replacing(content: CountryContent?) -> CountryDetail {
        CountryDetail(
            iso2: iso2, m49Region: m49Region, m49Subregion: m49Subregion, stats: stats, content: content,
            sources: sources, photo: photo, map: map, attribution: attribution
        )
    }
}
