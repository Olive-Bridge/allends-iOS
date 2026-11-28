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
    @State private var isShowingDefinition = false

    public var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero(topInset: proxy.safeAreaInsets.top)
                    VStack(alignment: .leading, spacing: 0) {
                        CountryTitleView(detail: detail)
                            .padding(.top, Layout.titleTop)
                        CountryInfoCard(detail: detail) { isShowingDefinition = true }
                            .padding(.top, theme.spacing(\.lg))
                        CountrySituationSection(situations: detail.situations)
                            .padding(.top, Layout.sectionTop)
                        PrayerTopicsList(topics: detail.prayerTopics)
                            .padding(.top, Layout.sectionTop)
                        CountrySourceFooter(sources: detail.sources, writtenAt: detail.writtenAt)
                            .padding(.vertical, theme.spacing(\.lg))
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
        CountryHeroImage(url: detail.photoURL)
            .overlay(alignment: .topLeading) {
                if let todayDate {
                    todayBadge(date: todayDate)
                        .padding(.leading, theme.metrics.spacing.screenHorizontal)
                        .padding(.top, topInset + theme.spacing(\.sm))
                }
            }
    }

    private func todayBadge(date: Date) -> some View {
        let day = date.formatted(.dateTime.month().day())
        return Text(String(localized: "오늘의 나라 · \(day)", bundle: .module))
            .appText(\.caption, color: \.textPrimary)
            .padding(.horizontal, theme.spacing(\.md))
            .padding(.vertical, Layout.badgeVerticalPadding)
            .background(theme.colors.surface.opacity(Layout.badgeOpacity), in: Capsule())
    }
}

private enum Layout {
    static let titleTop: CGFloat = 18
    static let sectionTop: CGFloat = 28
    static let badgeVerticalPadding: CGFloat = 6
    static let badgeOpacity: Double = 0.9
}

#Preview("라이트") {
    CountryProfileView(detail: .sample, todayDate: CountryDetail.sample.writtenAt)
        .safeAreaInset(edge: .bottom) {
            PrayButtonBar(countryName: CountryDetail.sample.displayName, isPrayed: false) {}
        }
        .appPreview(padding: false)
}

#Preview("다크") {
    CountryProfileView(detail: .sample, todayDate: nil)
        .safeAreaInset(edge: .bottom) {
            PrayButtonBar(countryName: CountryDetail.sample.displayName, isPrayed: true) {}
        }
        .appPreview(padding: false)
        .preferredColorScheme(.dark)
}
