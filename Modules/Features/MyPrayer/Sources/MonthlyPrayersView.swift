//
//  MonthlyPrayersView.swift
//  MyPrayer
//

import DesignSystem
import Domain
import SwiftUI

/// 월별 기도 기록. 달마다 기도한 날 수("10 / 31일")와 비율("32%")을 최근 달부터 보인다.
///
/// 자정이 지나 달이 바뀔 수 있으므로 나타날 때·앱이 다시 활성화될 때·날짜가 바뀔 때 다시 계산한다.
public struct MonthlyPrayersView: View {
    public init(viewModel: MonthlyPrayersViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    @State private var viewModel: MonthlyPrayersViewModel

    public var body: some View {
        MonthlyPrayersContent(months: viewModel.months)
            .onAppear { viewModel.load() }
            .onDeviceDayRefresh { viewModel.load() }
    }
}

/// 값으로 그리는 본문. 미리보기가 ViewModel 없이 쓴다.
private struct MonthlyPrayersContent: View {
    let months: [MonthlyPrayer]

    @Environment(\.theme) private var theme

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(months.enumerated()), id: \.element.month) { index, month in
                    if index > 0 {
                        theme.colors.separator.frame(height: Layout.dividerHeight)
                    }
                    row(month)
                }
            }
            .background(
                theme.colors.surface,
                in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
            )
            .padding(.vertical, theme.spacing(\.sm))
            .appScreenPadding()
        }
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "월별 기도", bundle: .localizedModule))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ month: MonthlyPrayer) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            HStack(alignment: .firstTextBaseline, spacing: theme.spacing(\.sm)) {
                Text(PrayerFormat.monthTitle(month))
                    .appText(\.bodyMedium, color: \.textPrimary)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(PrayerFormat.dayFraction(month))
                    .appText(\.bodySmall, color: \.textSecondary)
                Text(PrayerFormat.percent(month))
                    .appText(\.bodyMedium, color: \.accent)
                    .fontWeight(.bold)
            }
            ProgressView(value: month.fraction)
                .progressViewStyle(PrayedProgressStyle())
                .accessibilityHidden(true)
        }
        .padding(theme.spacing(\.lg))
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
            MonthlyPrayersContent(months: [
                MonthlyPrayer(month: .now, prayedDays: 10, dayCount: 31),
                MonthlyPrayer(month: .distantPast, prayedDays: 30, dayCount: 30),
            ])
        }
        .appPreview(padding: false)
    }
#endif
