//
//  RemainingCountriesList.swift
//  MyPrayer
//

import CountryProfile
import DesignSystem
import Domain
import SwiftUI

/// 아직 기도하지 않은 나라. 대륙마다 진행도("12 / 54개국")와 나라 이름순 카드를 보인다.
///
/// 모두 기도한 대륙은 진행도만 남긴다. 남은 나라가 하나도 없으면 완료 문구를 보인다.
struct RemainingCountriesList: View {
    let continents: [ContinentProgress]
    let onOpen: (String) -> Void

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale

    var body: some View {
        if continents.allSatisfy(\.remainingISO2s.isEmpty) {
            completed
        } else {
            LazyVStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
                ForEach(continents, id: \.continent) { progress in
                    section(progress)
                }
            }
            .padding(.top, theme.spacing(\.xs))
        }
    }

    private var completed: some View {
        Text(String(localized: "모든 나라를 위해 기도했어요", bundle: .localizedModule))
            .appText(\.bodyMedium, color: \.textPrimary)
            .fontWeight(.bold)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, theme.spacing(\.xxl))
            .padding(.horizontal, theme.spacing(\.lg))
            .background(theme.colors.surface, in: cardShape)
    }

    private func section(_ progress: ContinentProgress) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            HStack(alignment: .firstTextBaseline) {
                Text(progress.continent?.displayName ?? String(localized: "그 밖의 지역", bundle: .localizedModule))
                    .fontWeight(.bold)
                Spacer()
                Text(PrayerFormat.fraction(prayed: progress.prayedCount, total: progress.totalCount))
            }
            .appText(\.bodySmall, color: \.textSecondary)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            if !progress.remainingISO2s.isEmpty {
                card(CountryNameOrder.sorted(progress.remainingISO2s, locale: locale))
            }
        }
    }

    private func card(_ countries: [CountryNameOrder.Entry]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(countries.enumerated()), id: \.element.iso2) { index, country in
                if index > 0 {
                    theme.colors.separator.frame(height: Layout.dividerHeight)
                }
                row(country)
            }
        }
        .background(theme.colors.surface, in: cardShape)
    }

    private func row(_ country: CountryNameOrder.Entry) -> some View {
        Button {
            onOpen(country.iso2)
        } label: {
            HStack(spacing: theme.spacing(\.md)) {
                if let flag = CountryFlag.emoji(iso2: country.iso2) {
                    Text(flag)
                        .font(.title2)
                        .accessibilityHidden(true)
                }
                Text(country.name)
                    .appText(\.bodyMedium, color: \.textPrimary)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(.forward)
                    .appIcon(\.xs, weight: .bold)
                    .foregroundStyle(theme.colors.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, theme.spacing(\.md))
            .padding(.horizontal, theme.spacing(\.lg))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    static let dividerHeight: CGFloat = 1
}

#if DEBUG
    #Preview {
        ScrollView {
            RemainingCountriesList(
                continents: PrayerStatistics.continentProgress(records: [], countries: CountrySummary.samples),
                onOpen: { _ in }
            )
        }
        .appPreview()
    }
#endif
