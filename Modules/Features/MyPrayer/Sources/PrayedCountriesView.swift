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

/// 기도한 나라 목록. 최신순 / 횟수순으로 정렬하고, 행을 누르면 국가 상세로 간다.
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
        PrayedCountriesContent(summary: viewModel.summary, records: viewModel.countries, router: router)
            .task { await viewModel.load() }
            // 자정을 넘기거나 다음 날 돌아오면 그사이 남긴 기록이 있을 수 있으므로 다시 계산한다.
            .onDeviceDayRefresh { await viewModel.load() }
    }
}

/// 요약과 나라별 기록으로 그리는 본문. 미리보기가 ViewModel 없이 쓴다.
private struct PrayedCountriesContent: View {
    let summary: PrayerSummary
    let records: [PrayedCountry]
    let router: any Routing

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale
    @State private var sort = PrayedCountrySort.recent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                summaryCard
                if records.isEmpty {
                    emptyState
                } else {
                    SortSegment(selection: $sort)
                    list
                }
            }
            .padding(.vertical, theme.spacing(\.sm))
            .appScreenPadding()
            .appReadableWidth()
        }
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "기도한 나라", bundle: .localizedModule))
        .navigationBarTitleDisplayMode(.inline)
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
        .padding(.top, theme.spacing(\.xs))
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
            router.push(WorldRoute.country(iso2: record.iso2))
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

/// 2분할 정렬 세그먼트. 홈 위에 고른 칸만 흰 바탕이다.
private struct SortSegment: View {
    @Binding var selection: PrayedCountrySort

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing(\.xs)) {
            ForEach(PrayedCountrySort.allCases, id: \.self) { sort in
                let isSelected = sort == selection
                Button {
                    withAnimation(.app(theme.metrics.duration.fast)) { selection = sort }
                } label: {
                    Text(sort.title)
                        .appText(\.bodyMedium, color: \.textPrimary)
                        .fontWeight(isSelected ? .bold : .medium)
                        .frame(maxWidth: .infinity, minHeight: Layout.segmentHeight)
                        .background(
                            isSelected ? theme.colors.surface : .clear,
                            in: RoundedRectangle(cornerRadius: Layout.segmentRadius, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(theme.spacing(\.xs))
        .background(
            theme.colors.controlTrack,
            in: RoundedRectangle(cornerRadius: Layout.trackRadius, style: .continuous)
        )
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    static let dividerHeight: CGFloat = 1
    static let segmentHeight: CGFloat = 36
    static let segmentRadius: CGFloat = 9
    static let trackRadius: CGFloat = 12
}

#if DEBUG
    #Preview {
        NavigationStack {
            PrayedCountriesContent(summary: .sample, records: PrayedCountry.samples, router: Router())
        }
        .appPreview(padding: false)
    }

    #Preview("기록 없음") {
        NavigationStack {
            PrayedCountriesContent(summary: .sampleFirstDay, records: [], router: Router())
        }
        .appPreview(padding: false)
    }
#endif
