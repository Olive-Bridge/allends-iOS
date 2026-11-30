//
//  ReportCountryPicker.swift
//  Settings
//

import CountryProfile
import DesignSystem
import Domain
import SwiftUI

/// 잘못된 정보를 신고할 나라 고르기. 저장된 나라 목록을 앱 언어 이름으로 보이고 이름으로 찾는다.
///
/// 나라는 고르지 않아도 된다. 맨 위의 '선택 안 함'으로 지울 수 있다.
struct ReportCountryPicker: View {
    let countries: [CountrySummary]
    @Binding var selection: String?

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    AppSearchField(placeholder: String(localized: "나라 이름으로 검색", bundle: .localizedModule), text: $query)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section {
                    if query.isEmpty {
                        row(title: String(localized: "선택 안 함", bundle: .localizedModule), iso2: nil)
                    }
                    ForEach(filtered, id: \.iso2) { entry in
                        row(title: entry.name, iso2: entry.iso2)
                    }
                } footer: {
                    if countries.isEmpty {
                        Text(String(localized: "나라 목록을 아직 받지 못했어요. 내용에 나라 이름을 적어 주세요.", bundle: .localizedModule))
                            .appText(\.caption, color: \.textSecondary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(theme.colors.background.ignoresSafeArea())
            .navigationTitle(String(localized: "나라 선택", bundle: .localizedModule))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(.close)
                            .appIcon(\.sm, weight: .semibold)
                            .appForeground(\.textPrimary)
                    }
                    .accessibilityLabel(String(localized: "닫기", bundle: .localizedModule))
                }
            }
        }
    }

    /// 이름순으로 정렬하고 검색어로 거른 나라.
    private var filtered: [(iso2: String, name: String)] {
        let named = countries.map { (iso2: $0.iso2, name: CountryDetail.displayName(iso2: $0.iso2, locale: locale)) }
        let matched = query.isEmpty ? named : named.filter { $0.name.localizedStandardContains(query) }
        return matched.sorted { lhs, rhs in
            lhs.name.compare(rhs.name, options: [.caseInsensitive], range: nil, locale: locale) == .orderedAscending
        }
    }

    private func row(title: String, iso2: String?) -> some View {
        Button {
            selection = iso2
            dismiss()
        } label: {
            HStack {
                Text(title)
                    .appText(\.bodyLarge, color: iso2 == nil ? \.textSecondary : \.textPrimary)
                Spacer()
                if iso2 == selection {
                    Image(.checkmark)
                        .appIcon(\.sm, weight: .semibold)
                        .appForeground(\.accent)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(theme.colors.surface)
        .accessibilityAddTraits(iso2 == selection ? [.isSelected] : [])
    }
}
