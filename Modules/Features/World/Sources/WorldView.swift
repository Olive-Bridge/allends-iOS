//
//  WorldView.swift
//  World
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SwiftUI
import WorldInterface

/// 세계 탭 첫 화면. 세계 현황, 검색, 대륙 탭, 고정한 나라, 색인별 국가 목록.
///
/// 밀기(`swipeActions`)와 끌어서 순서 바꾸기(`onMove`)를 쓰려고 화면 전체를 `List` 로 만든다.
/// 세계 현황과 나라 목록은 나타날 때 저장본 → 서버 순으로 읽는다.
public struct WorldView: View {
    public init(viewModel: WorldViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: WorldViewModel
    private let router: any Routing

    private var countries: [CountrySummary] {
        viewModel.countryList
    }

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale
    @State private var query = ""
    @State private var filter = ContinentFilter.all
    @State private var isEditingPinned = false
    @State private var isShowingDefinition = false

    /// 고정한 나라. 앞이 위다.
    private var pinned: [String] {
        viewModel.pinned
    }

    private var indexKeys: [String] {
        IndexKey.keys(for: locale)
    }

    /// 대륙 탭과 검색어를 거친 나라. 나라마다 국가명을 찾으므로 본문에서 한 번만 부른다.
    private var visibleISO2s: [String] {
        let term = WorldListState.searchTerm(query)
        let locale = locale
        return countries
            .filter { filter.includes($0) }
            .map(\.iso2)
            .filter { iso2 in
                WorldListState.matches(
                    name: CountryDetail.displayName(iso2: iso2, locale: locale),
                    term: term,
                    locale: locale
                )
            }
    }

    private func visiblePinned(in visible: [String]) -> [String] {
        let visibleSet = Set(visible)
        return pinned.filter { visibleSet.contains($0) }
    }

    private func sections(for visible: [String]) -> [CountrySection] {
        let pinnedSet = Set(pinned)
        return CountrySection.make(
            iso2s: visible.filter { !pinnedSet.contains($0) },
            keys: indexKeys,
            locale: locale,
            name: { CountryDetail.displayName(iso2: $0, locale: locale) }
        )
    }

    public var body: some View {
        let visible = visibleISO2s
        let visiblePinned = visiblePinned(in: visible)
        let sections = sections(for: visible)
        let isReordering = WorldListState.isReordering(
            isEditing: isEditingPinned,
            visiblePinnedCount: visiblePinned.count
        )
        return ScrollViewReader { proxy in
            List {
                header(visibleCount: visible.count)
                if !visiblePinned.isEmpty {
                    PinnedCountriesSection(
                        iso2s: visiblePinned,
                        isEditing: isReordering,
                        onToggleEditing: { isEditingPinned.toggle() },
                        onOpen: open,
                        onUnpin: unpin,
                        onMove: { movePinned(visible: visiblePinned, from: $0, to: $1) }
                    )
                }
                CountryListView(sections: sections, onOpen: open, onPin: pin)
                switch viewModel.countries {
                case .loading:
                    countriesLoading
                case .failed:
                    countriesFailed
                case .loaded where visible.isEmpty:
                    emptyResult
                case .loaded:
                    EmptyView()
                }
                footer
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 0)
            .environment(\.editMode, .constant(isReordering ? .active : .inactive))
            // 고정 나라가 1개 이하만 보이게 되면 편집도 끝낸다. 다시 보여도 편집 모드로 돌아오지 않는다.
            .onChange(of: isReordering) { _, reordering in
                if !reordering {
                    isEditingPinned = false
                }
            }
            .modifier(
                IndexBarOverlay(keys: indexKeys, availableKeys: Set(sections.map(\.key))) { key in
                    withAnimation { proxy.scrollTo(key, anchor: .top) }
                }
            )
        }
        .background(theme.colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .appFittedSheet(isPresented: $isShowingDefinition) {
            UnreachedDefinitionView()
        }
        .task { await viewModel.load() }
    }

    // MARK: - 머리

    private func header(visibleCount: Int) -> some View {
        Section {
            VStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
                AppScreenHeader(eyebrow: eyebrow, title: String(localized: "세계 현황", bundle: .localizedModule))
                summary
                AppSearchField(placeholder: String(localized: "나라 이름으로 검색", bundle: .localizedModule), text: $query)
                ContinentTabBar(selection: $filter)
                HStack {
                    Text(filter.title)
                        .fontWeight(.bold)
                    Spacer()
                    Text(countSummary(visibleCount: visibleCount))
                }
                .appText(\.bodySmall, color: \.textSecondary)
                .background {
                    GeometryReader { geometry in
                        Color.clear.preference(
                            key: ListTopPreferenceKey.self,
                            value: geometry.frame(in: .named(IndexBarOverlay.space)).maxY
                        )
                    }
                }
            }
            .padding(.top, theme.spacing(\.sm))
            .listRowInsets(Self.headerInsets)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
    }

    /// "N개 나라를 위한 기도". 나라 목록을 불러오기 전에는 자리만 비워 둔다.
    private var eyebrow: String? {
        let count = viewModel.countryList.count
        guard count > 0 else { return nil }
        return String(localized: "\(count)개 나라를 위한 기도", bundle: .localizedModule)
    }

    @ViewBuilder
    private var summary: some View {
        switch viewModel.stats {
        case .loading:
            AppSkeleton(height: Layout.summaryPlaceholderHeight, cornerRadius: \.lg)
                .accessibilityLabel(String(localized: "세계 현황을 불러오는 중", bundle: .localizedModule))
        case let .loaded(stats):
            WorldSummaryCard(stats: stats) { isShowingDefinition = true }
        case .failed:
            HStack {
                Text(String(localized: "세계 현황을 불러오지 못했어요", bundle: .localizedModule))
                    .appText(\.bodyMedium, color: \.textSecondary)
                Spacer()
                Button(String(localized: "다시 시도", bundle: .localizedModule)) {
                    Task { await viewModel.load() }
                }
                .buttonStyle(.appTextButton)
            }
            .padding(theme.spacing(\.lg))
            .background(
                theme.colors.surface,
                in: RoundedRectangle(cornerRadius: theme.radius(\.lg), style: .continuous)
            )
        }
    }

    private var countriesLoading: some View {
        Section {
            ProgressView()
                .tint(theme.colors.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, theme.spacing(\.lg))
                .listRowInsets(WorldListLayout.rowInsets)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }
    }

    private var countriesFailed: some View {
        Section {
            AppStatusView.offline { Task { await viewModel.load() } }
                .listRowInsets(WorldListLayout.rowInsets)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }
    }

    private var emptyResult: some View {
        Section {
            Text(String(localized: "검색 결과가 없어요", bundle: .localizedModule))
                .appText(\.bodyMedium, color: \.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, theme.spacing(\.lg))
                .listRowInsets(WorldListLayout.rowInsets)
                .listRowSeparator(.hidden)
                .listRowBackground(CardRowBackground(isFirst: true, isLast: true, fill: \.surface))
        }
    }

    private var footer: some View {
        Section {
            Text(attribution)
                .font(.caption2)
                .foregroundStyle(theme.colors.textSecondary)
                .tint(theme.colors.accent)
                .padding(.vertical, theme.spacing(\.lg))
                .listRowInsets(Self.headerInsets)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }
    }

    private var attribution: AttributedString {
        JoshuaProjectAttribution.text(suffix: String(localized: " · 대륙 구분: 유엔 M49", bundle: .localizedModule))
    }

    /// 목록 제목 오른쪽 수. 검색 중이면 찾은 나라 수, 아니면 대륙 탭의 전체 나라 수다.
    private func countSummary(visibleCount: Int) -> String {
        guard WorldListState.isSearching(query) else {
            return String(localized: "\(filter.countryCount(in: countries))개국", bundle: .localizedModule)
        }
        return String(localized: "검색 결과 \(visibleCount)개국", bundle: .localizedModule)
    }

    // MARK: - 동작

    private func open(_ iso2: String) {
        router.push(WorldRoute.country(iso2: iso2))
    }

    private func pin(_ iso2: String) {
        withAnimation { viewModel.pin(iso2) }
    }

    private func unpin(_ iso2: String) {
        withAnimation { viewModel.unpin(iso2) }
    }

    /// 머리 영역은 화면 폭을 다 쓴다.
    private static let headerInsets = EdgeInsets(
        top: 0,
        leading: WorldListLayout.screenHorizontal,
        bottom: 0,
        trailing: WorldListLayout.screenHorizontal
    )

    /// 보이는 고정 목록의 위치를 전체 고정 목록의 위치로 바꿔 옮긴다.
    /// - Parameter visible: 본문에서 구한 보이는 고정 목록. 국가명을 다시 찾지 않도록 넘겨받는다.
    private func movePinned(visible: [String], from source: IndexSet, to destination: Int) {
        viewModel.movePinned(visible: visible, from: source, to: destination)
    }
}

private enum Layout {
    /// 세계 현황 카드를 불러오는 동안의 자리 높이. 카드(2×2 수치)와 비슷하게 맞춘다.
    static let summaryPlaceholderHeight: CGFloat = 200
}
