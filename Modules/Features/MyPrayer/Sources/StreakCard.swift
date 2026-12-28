//
//  StreakCard.swift
//  MyPrayer
//

import DesignSystem
import Domain
import SwiftUI

/// 강조색 바탕의 연속 기록 카드. "7일째 기도하고 있어요"와 최근 7일.
///
/// 연속 기록이 0일이면(처음 설치한 날, 기록이 끊긴 뒤) 일수 대신 시작을 권하는 문구를 보인다.
/// 날짜 원은 기도한 날 체크, 빠진 날 엑스, 첫 기록 전 날과 아직 기도하지 않은 오늘은 비워 둔다.
struct StreakCard: View {
    let summary: PrayerSummary

    @Environment(\.theme) private var theme
    @Environment(\.calendar) private var calendar
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.spacing) {
            headline
            days
        }
        .padding(Layout.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            theme.colors.accentFill,
            in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
        )
    }

    @ViewBuilder
    private var headline: some View {
        // 작은 글자("하루도 빠짐없이", 요일)도 onAccent 다. 세계 현황 카드처럼 onAccentSecondary 로 낮추지 않았다.
        if summary.streakDays > 0 {
            Text(String(localized: "하루도 빠짐없이", bundle: .localizedModule))
                .appText(\.caption, color: \.onAccent)
            // 접근성 글자 크기에서는 "N일째"가 커져 옆 문구가 여러 줄로 꺾이므로 세로로 쌓는다.
            streakLayout {
                Text(String(localized: "\(summary.streakDays)일째", bundle: .localizedModule))
                    .appText(\.figureXLarge, color: \.onAccent)
                Text(String(localized: "기도하고 있어요", bundle: .localizedModule))
                    .appText(\.titleSmall, color: \.onAccent)
                    .fontWeight(.medium)
            }
            .accessibilityElement(children: .combine)
        } else {
            Text(String(localized: "오늘부터 함께해요", bundle: .localizedModule))
                .appText(\.caption, color: \.onAccent)
            Text(String(localized: "오늘 첫 기도를 시작해 보세요", bundle: .localizedModule))
                .appText(\.figureMedium, color: \.onAccent)
        }
    }

    private var streakLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: theme.spacing(\.xxs)))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: theme.spacing(\.xs)))
    }

    /// 최근 7일. 요일이 모두 한 줄에 들어가는 가장 큰 글자를 일곱 칸에 똑같이 쓴다(단어 중간에서 끊기지 않게).
    /// 기본 크기에서도 넘치는 말("Aujourd’hui")만 여러 줄로 두고, 원은 위쪽에 맞춘다.
    private var days: some View {
        ViewThatFits(in: .horizontal) {
            dayRow(isSingleLine: true)
            dayRow(isSingleLine: true)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            dayRow(isSingleLine: true)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
            dayRow(isSingleLine: false)
                .dynamicTypeSize(...DynamicTypeSize.large)
        }
    }

    private func dayRow(isSingleLine: Bool) -> some View {
        HStack(alignment: .top, spacing: Layout.daySpacing) {
            ForEach(Array(summary.recentDays.enumerated()), id: \.offset) { index, status in
                day(index: index, status: status, isSingleLine: isSingleLine)
            }
        }
    }

    private func day(index: Int, status: PrayerDayStatus, isSingleLine: Bool) -> some View {
        let isToday = index == summary.recentDays.count - 1
        let offset = index - (summary.recentDays.count - 1)
        let date = calendar.date(byAdding: .day, value: offset, to: summary.today) ?? summary.today
        let label = isToday
            ? String(localized: "오늘", bundle: .localizedModule)
            : date.formatted(.dateTime.weekday(.abbreviated).locale(AppLocalization.locale))
        return VStack(spacing: Layout.dayLabelSpacing) {
            Circle()
                .fill(fill(for: status))
                .frame(width: Layout.circle, height: Layout.circle)
                .overlay { mark(status: status, isToday: isToday) }
                .padding(isToday ? Layout.todayRingGap : 0)
                .overlay {
                    if isToday {
                        Circle().strokeBorder(theme.colors.onAccent, lineWidth: Layout.todayRingWidth)
                    }
                }
                .frame(width: Layout.dayFrame, height: Layout.dayFrame)
            Text(label)
                .appText(\.footnote, color: \.onAccent)
                .fontWeight(isToday ? .bold : .regular)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: isSingleLine, vertical: false)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(accessibilityStatus(status, isToday: isToday))
    }

    private func fill(for status: PrayerDayStatus) -> Color {
        switch status {
        case .prayed: theme.colors.onAccent
        case .notPrayed: theme.colors.onAccent.opacity(Layout.notPrayedOpacity)
        case .beforeStart: theme.colors.onAccent.opacity(Layout.beforeStartOpacity)
        }
    }

    /// 기도한 날은 체크, 지난날 빠진 날은 엑스. 오늘 아직 안 했거나 첫 기록 전 날은 비워 둔다.
    @ViewBuilder
    private func mark(status: PrayerDayStatus, isToday: Bool) -> some View {
        switch status {
        case .prayed:
            Image(.checkmark)
                .appIcon(\.xs, weight: .heavy)
                .foregroundStyle(theme.colors.accentFill)
                .accessibilityHidden(true)
        case .notPrayed where !isToday:
            Image(.close)
                .appIcon(\.xs, weight: .heavy)
                .foregroundStyle(theme.colors.onAccent)
                .accessibilityHidden(true)
        case .notPrayed, .beforeStart:
            EmptyView()
        }
    }

    private func accessibilityStatus(_ status: PrayerDayStatus, isToday: Bool) -> String {
        switch status {
        case .prayed:
            String(localized: "기도함", bundle: .localizedModule)
        case .notPrayed where isToday:
            String(localized: "아직 기도 안 함", bundle: .localizedModule)
        case .notPrayed:
            String(localized: "기도 안 함", bundle: .localizedModule)
        case .beforeStart:
            String(localized: "기록 전", bundle: .localizedModule)
        }
    }
}

private enum Layout {
    static let padding: CGFloat = 20
    static let cornerRadius: CGFloat = 18
    static let spacing: CGFloat = 14
    static let daySpacing: CGFloat = 6
    static let dayLabelSpacing: CGFloat = 6
    static let circle: CGFloat = 28
    static let todayRingGap: CGFloat = 5
    static let todayRingWidth: CGFloat = 2
    /// 원 28 + 오늘 고리 간격 5 × 2. 모든 날의 칸 크기를 같게 둔다.
    static let dayFrame: CGFloat = 38
    static let notPrayedOpacity: Double = 0.25
    /// 기록 전 날은 빠진 날보다 더 흐리게 둔다.
    static let beforeStartOpacity: Double = 0.12
}

#if DEBUG
    #Preview {
        StreakCard(summary: .sample)
            .appPreview()
    }

    #Preview("접근성 글자 크기") {
        StreakCard(summary: .sample)
            .appPreview()
            .dynamicTypeSize(.accessibility3)
    }

    #Preview("처음 설치한 날") {
        StreakCard(summary: .sampleFirstDay)
            .appPreview()
    }

    #Preview("빠진 날 · 오늘 아직") {
        StreakCard(
            summary: PrayerSummary(
                streakDays: 0,
                recentDays: [.beforeStart, .prayed, .notPrayed, .prayed, .prayed, .notPrayed, .notPrayed],
                today: .now,
                totalDays: 4,
                monthDays: 4,
                prayedCountryCount: 3,
                allCountryCount: 197
            )
        )
        .appPreview()
    }
#endif
