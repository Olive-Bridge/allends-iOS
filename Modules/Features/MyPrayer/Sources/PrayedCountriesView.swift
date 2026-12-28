//
//  PrayedCountriesView.swift
//  MyPrayer
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SwiftUI
import WorldInterface

/// 나라별 기도. 기도한 나라(최신순 / 횟수순)와 아직 기도하지 않은 나라(대륙별)를 오가고, 행을 누르면 국가 상세로 간다.
///
/// 국가 상세에서 기도하고 돌아올 수 있으므로 나타날 때·앱이 다시 활성화될 때·날짜가 바뀔 때 기기 기록으로 다시 계산한다.
public struct PrayedCountriesView: View {
    public init(viewModel: PrayedCountriesViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: PrayedCountriesViewModel
    private let router: any Routing

    public var body: some View {
        PrayedCountriesContent(
            summary: viewModel.summary,
            records: viewModel.countries,
            remaining: viewModel.remaining,
            remainingCount: viewModel.remainingCount,
            router: router,
            onRetry: { Task { await viewModel.load() } }
        )
        .task { await viewModel.load() }
        // 자정을 넘기거나 다음 날 돌아오면 그사이 남긴 기록이 있을 수 있으므로 다시 계산한다.
        .onDeviceDayRefresh { await viewModel.load() }
    }
}

/// 요약과 나라별 기록으로 그리는 본문. 미리보기가 ViewModel 없이 쓴다.
private struct PrayedCountriesContent: View {
    let summary: PrayerSummary
    let records: [PrayedCountry]
    let remaining: PrayedCountriesViewModel.RemainingState
    let remainingCount: Int
    let router: any Routing
    let onRetry: () -> Void

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale
    @State private var sort = PrayedCountrySort.recent
    @State private var tab = PrayedCountriesTab.prayed

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                summaryCard
                PrayedCountriesTabBar(
                    selection: $tab,
                    prayedCount: records.count,
                    remainingCount: remainingCount
                )
                switch tab {
                case .prayed: prayedContent
                case .remaining: remainingContent
                }
            }
            .padding(.vertical, theme.spacing(\.sm))
            .appScreenPadding()
        }
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "나라별 기도", bundle: .localizedModule))
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var prayedContent: some View {
        if records.isEmpty {
            emptyState
        } else {
            PrayedCountrySortMenu(selection: $sort)
                .frame(maxWidth: .infinity, alignment: .trailing)
            list
        }
    }

    @ViewBuilder
    private var remainingContent: some View {
        switch remaining {
        case .loading:
            ProgressView()
                .tint(theme.colors.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, theme.spacing(\.xxl))
        case .failed:
            AppStatusView.offline(retry: onRetry)
        case let .loaded(continents):
            RemainingCountriesList(continents: continents, onOpen: open)
        }
    }

    private func open(_ iso2: String) {
        router.push(WorldRoute.country(iso2: iso2))
    }

    private var list: some View {
        let sorted = sort.sorted(records)
        return VStack(spacing: 0) {
            ForEach(Array(sorted.enumerated()), id: \.element.iso2) { index, record in
                if index > 0 {
                    theme.colors.separator.frame(height: Layout.dividerHeight)
                }
                row(record)
            }
        }
        .background(
            theme.colors.surface,
            in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
        )
    }

    /// 아직 기도한 나라가 없을 때.
    private var emptyState: some View {
        VStack(spacing: theme.spacing(\.xs)) {
            Text(String(localized: "아직 기도한 나라가 없어요", bundle: .localizedModule))
                .appText(\.bodyMedium, color: \.textPrimary)
                .fontWeight(.bold)
            Text(String(localized: "오늘의 나라나 세계 탭에서 기도하면 여기에 쌓여요", bundle: .localizedModule))
                .appText(\.bodySmall, color: \.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, theme.spacing(\.xxl))
        .padding(.horizontal, theme.spacing(\.lg))
        .background(
            theme.colors.surface,
            in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
        )
    }

    private var summaryCard: some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing(\.sm)) {
            Text(PrayerFormat.prayedPercent(summary))
                .appText(\.figureLarge, color: \.accent)
            Text(PrayerFormat.prayedFraction(summary))
                .appText(\.bodySmall, color: \.textSecondary)
        }
        .padding(theme.spacing(\.lg))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func row(_ record: PrayedCountry) -> some View {
        Button {
            open(record.iso2)
        } label: {
            HStack(spacing: theme.spacing(\.md)) {
                if let flag = CountryFlag.emoji(iso2: record.iso2) {
                    Text(flag)
                        .font(.title2)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
                    Text(CountryDetail.displayName(iso2: record.iso2, locale: locale))
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(.medium)
                    Text(
                        String(
                            localized: "마지막 기도 \(record.lastPrayedAt.formatted(.dateTime.month().day().locale(AppLocalization.locale)))",
                            bundle: .localizedModule
                        )
                    )
                    .appText(\.caption, color: \.textSecondary)
                }
                Spacer()
                Text(String(localized: "\(record.count)번", bundle: .localizedModule))
                    .appText(\.bodyMedium, color: \.accent)
                    .fontWeight(.bold)
            }
            .padding(.vertical, theme.spacing(\.md))
            .padding(.horizontal, theme.spacing(\.lg))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    static let dividerHeight: CGFloat = 1
}

#if DEBUG
    #Preview {
        NavigationStack {
            PrayedCountriesContent(
                summary: .sample,
                records: PrayedCountry.samples,
                remaining: .loaded(PrayerStatistics.continentProgress(records: [], countries: CountrySummary.samples)),
                remainingCount: CountrySummary.samples.count,
                router: Router(),
                onRetry: {}
            )
        }
        .appPreview(padding: false)
    }

    #Preview("기록 없음") {
        NavigationStack {
            PrayedCountriesContent(
                summary: .sampleFirstDay,
                records: [],
                remaining: .failed,
                remainingCount: CountryCatalog.totalCount,
                router: Router(),
                onRetry: {}
            )
        }
        .appPreview(padding: false)
    }
#endif
