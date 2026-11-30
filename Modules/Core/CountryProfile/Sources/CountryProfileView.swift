//
//  CountryProfileView.swift
//  CountryProfile
//

import DesignSystem
import Domain
import SwiftUI

/// 오늘의 나라와 국가 상세가 함께 쓰는 10개 항목 화면.
///
/// 사진이 화면 맨 위에 붙도록 위쪽 안전 영역을 무시한다. 하단 기도 버튼은 호출부가
/// `.safeAreaInset(edge: .bottom) { PrayButtonBar(...) }` 로 붙인다.
public struct CountryProfileView: View {
    /// - Parameter todayDate: 있으면 사진 위에 "오늘의 나라 · M월 d일" 캡슐을 보인다(오늘 탭 전용).
    public init(detail: CountryDetail, todayDate: Date?) {
        self.detail = detail
        self.todayDate = todayDate
    }

    private let detail: CountryDetail
    private let todayDate: Date?

    @Environment(\.theme) private var theme
    @Environment(\.displayScale) private var displayScale
    @State private var isShowingDefinition = false

    public var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero(topInset: proxy.safeAreaInsets.top)
                    VStack(alignment: .leading, spacing: 0) {
                        CountryTitleView(detail: detail)
                            .padding(.top, Layout.titleTop)
                        // 수치 원천과 서버 캐시가 모두 없으면 stats 가 nil 이다. 그때는 정보 카드를 빼고 본문만 보인다.
                        if let stats = detail.stats {
                            CountryInfoCard(
                                stats: stats,
                                mapBaseURL: MapImageURL.preferred(detail.map.base, scale: displayScale),
                                mapHighlightURL: MapImageURL.preferred(detail.map.highlight, scale: displayScale)
                            ) { isShowingDefinition = true }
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
                            attribution: detail.attribution,
                            showsAttribution: detail.stats != nil
                        )
                    }
                    .appScreenPadding()
                }
                .appReadableWidth()
            }
            .ignoresSafeArea(.container, edges: .top)
        }
        .background(theme.colors.background.ignoresSafeArea())
        .appFittedSheet(isPresented: $isShowingDefinition) {
            UnreachedDefinitionView()
        }
    }

    private func hero(topInset: CGFloat) -> some View {
        CountryHeroImage(url: detail.photo?.url)
            .overlay(alignment: .topLeading) {
                if let todayDate {
                    todayBadge(date: todayDate)
                        .padding(.leading, theme.metrics.spacing.screenHorizontal)
                        .padding(.top, topInset + theme.spacing(\.sm))
                }
            }
    }

    private func todayBadge(date: Date) -> some View {
        let day = date.formatted(.dateTime.month().day().locale(AppLocalization.locale))
        return Text(String(localized: "오늘의 나라 · \(day)", bundle: .localizedModule))
            .appText(\.caption, color: \.textPrimary)
            .padding(.horizontal, theme.spacing(\.md))
            .padding(.vertical, Layout.badgeVerticalPadding)
            .background(theme.colors.surface.opacity(Layout.badgeOpacity), in: Capsule())
    }
}

private enum Layout {
    static let titleTop: CGFloat = 18
    static let sectionTop: CGFloat = 24
    static let badgeVerticalPadding: CGFloat = 6
    static let badgeOpacity: Double = 0.9
}

#if DEBUG
    #Preview("라이트") {
        CountryProfileView(detail: .sample, todayDate: .now)
            .safeAreaInset(edge: .bottom) {
                PrayButtonBar(countryName: CountryDetail.sample.displayName(locale: .current), isPrayed: false) {}
            }
            .appPreview(padding: false)
    }

    #Preview("다크") {
        CountryProfileView(detail: .sample, todayDate: nil)
            .safeAreaInset(edge: .bottom) {
                PrayButtonBar(countryName: CountryDetail.sample.displayName(locale: .current), isPrayed: true) {}
            }
            .appPreview(padding: false)
            .preferredColorScheme(.dark)
    }

    #Preview("수치 없음") {
        CountryProfileView(detail: CountryDetail.sample.replacing(stats: nil), todayDate: nil)
            .appPreview(padding: false)
    }

    #Preview("본문 없음") {
        CountryProfileView(detail: CountryDetail.sample.replacing(content: nil), todayDate: nil)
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
