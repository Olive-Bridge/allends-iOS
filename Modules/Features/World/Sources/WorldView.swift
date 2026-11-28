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
public struct WorldView: View {
    /// - Parameter pinnedISO2s: 처음 고정해 둘 나라. 기능 단계에서 기기 저장소로 옮긴다.
    public init(
        summary: WorldSummary,
        countries: [CountrySummary],
        pinnedISO2s: [String] = [],
        router: any Routing
    ) {
        self.summary = summary
        self.countries = countries
        self.router = router
        _pinned = State(initialValue: pinnedISO2s)
    }

    private let summary: WorldSummary
    private let countries: [CountrySummary]
    private let router: any Routing

    @Environment(\.theme) private var theme
    @State private var query = ""
    @State private var filter = ContinentFilter.all
    /// 고정한 순서를 유지한다.
    @State private var pinned: [String]
    @State private var isEditingPinned = false
    @State private var isShowingDefinition = false

    private var indexKeys: [String] {
        IndexKey.keys(for: .current)
    }

    /// 대륙 탭과 검색어를 거친 나라. 나라마다 국가명을 찾으므로 본문에서 한 번만 부른다.
    private var visibleISO2s: [String] {
        let term = WorldListState.searchTerm(query)
        return countries
            .filter { filter.includes($0) }
            .map(\.iso2)
            .filter { term.isEmpty || CountryDetail.displayName(iso2: $0).localizedCaseInsensitiveContains(term) }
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
            name: CountryDetail.displayName(iso2:)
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
                if visible.isEmpty {
                    emptyResult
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
    }

    // MARK: - 머리

    private func header(visibleCount: Int) -> some View {
        Section {
            VStack(alignment: .leading, spacing: theme.spacing(\.lg)) {
                Text(String(localized: "세계", bundle: .module))
                    .appText(\.display, color: \.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                WorldSummaryCard(summary: summary) { isShowingDefinition = true }
                AppSearchField(placeholder: String(localized: "나라 이름으로 검색", bundle: .module), text: $query)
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

    private var emptyResult: some View {
        Section {
            Text(String(localized: "검색 결과가 없어요", bundle: .module))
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
        JoshuaProjectAttribution.text(suffix: String(localized: " · 대륙 구분: 유엔 M49", bundle: .module))
    }

    /// 목록 제목 오른쪽 수. 검색 중이면 찾은 나라 수, 아니면 대륙 탭의 전체 나라 수다.
    private func countSummary(visibleCount: Int) -> String {
        guard WorldListState.isSearching(query) else {
            return String(localized: "\(filter.countryCount(in: summary))개국", bundle: .module)
        }
        return String(localized: "검색 결과 \(visibleCount)개국", bundle: .module)
    }

    // MARK: - 동작

    private func open(_ iso2: String) {
        router.push(WorldRoute.country(iso2: iso2))
    }

    private func pin(_ iso2: String) {
        guard !pinned.contains(iso2) else { return }
        withAnimation { pinned.append(iso2) }
    }

    private func unpin(_ iso2: String) {
        withAnimation { pinned.removeAll { $0 == iso2 } }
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
        pinned = PinnedOrder.reorder(pinned: pinned, visible: visible, from: source, to: destination)
    }
}

#Preview {
    NavigationStack {
        WorldView(summary: .sample, countries: CountrySummary.samples, pinnedISO2s: ["MM", "SO"], router: Router())
    }
    .appPreview(padding: false)
}
