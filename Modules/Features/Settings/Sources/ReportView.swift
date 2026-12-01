//
//  ReportView.swift
//  Settings
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SwiftUI

/// 오류 신고 작성 화면. 종류, (잘못된 정보면) 나라, 내용을 받아 서버로 보낸다.
///
/// 보내면 이전 화면으로 돌아가고, 설정 화면이 보냈다는 토스트를 띄운다. 실패하면 입력을 남기고 이유를 알린다.
/// 쓰던 내용이 있으면 뒤로 가기 전에 확인한다.
public struct ReportView: View {
    public init(viewModel: ReportViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: ReportViewModel
    private let router: any Routing

    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale
    @State private var isPickingCountry = false
    @State private var toast: AppToast?
    @State private var dialog: AppDialog?
    @FocusState private var isEditing: Bool

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                ReportSection(title: String(localized: "종류", bundle: .localizedModule)) {
                    ReportCategoryCard(selection: $viewModel.category)
                }
                if viewModel.category == .wrongInfo {
                    ReportSection(title: String(localized: "나라 (선택)", bundle: .localizedModule)) {
                        ReportCountryRow(countryName: selectedCountryName) {
                            isPickingCountry = true
                        }
                    }
                }
                ReportSection(title: String(localized: "내용", bundle: .localizedModule)) {
                    editor
                    lengthNote
                }
                Text(String(
                    localized: "앱 버전·iOS 버전·기기 모델·언어가 함께 전송돼요. 개인정보는 보내지 않아요.",
                    bundle: .localizedModule
                ))
                .appText(\.caption, color: \.textSecondary)
                submitButton
            }
            .appScreenPadding()
            .appReadableWidth()
            .padding(.vertical, theme.spacing(\.lg))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "오류 신고", bundle: .localizedModule))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.hasUnsentInput || viewModel.isSending)
        .toolbar {
            // 보내는 중에는 뒤로 가지 못한다. 쓴 내용이 있으면 버릴지 묻는다.
            if viewModel.hasUnsentInput, !viewModel.isSending {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dialog = .discardChanges { router.pop() }
                    } label: {
                        Image(.back)
                            .appIcon(\.md, weight: .semibold)
                            .appForeground(\.accent)
                    }
                    .accessibilityLabel(String(localized: "뒤로", bundle: .localizedModule))
                }
            }
            // 키보드가 보내기 버튼을 가리므로 키보드 위에 닫기 버튼을 둔다.
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(String(localized: "완료", bundle: .localizedModule)) {
                    isEditing = false
                }
            }
        }
        .sheet(isPresented: $isPickingCountry) {
            ReportCountryPicker(countries: viewModel.countries, selection: $viewModel.iso2)
                .inheritsAppTextSize()
        }
        .appDialog($dialog)
        .appToast($toast)
        .task { await viewModel.load() }
        .task(id: viewModel.cooldownEndsAt) { await viewModel.waitForCooldown() }
        .onChange(of: viewModel.didSend) { _, didSend in
            if didSend {
                router.pop()
            }
        }
        .onChange(of: viewModel.failureCount) {
            if let failure = viewModel.failure {
                toast = .error(Self.title(for: failure), message: Self.message(for: failure))
            }
        }
    }

    // MARK: - 입력

    private var selectedCountryName: String? {
        viewModel.iso2.map { CountryDetail.displayName(iso2: $0, locale: locale) }
    }

    private var editor: some View {
        TextEditor(text: $viewModel.content)
            .focused($isEditing)
            .appText(\.bodyLarge, color: \.textPrimary)
            .scrollContentBackground(.hidden)
            .padding(theme.spacing(\.sm))
            .frame(minHeight: Layout.editorMinHeight)
            .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous))
            .overlay(alignment: .topLeading) {
                if viewModel.content.isEmpty {
                    Text(String(localized: "어떤 문제가 있었는지 적어 주세요.", bundle: .localizedModule))
                        .appText(\.bodyLarge, color: \.textTertiary)
                        .padding(.horizontal, theme.spacing(\.md))
                        .padding(.vertical, theme.spacing(\.md))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityLabel(String(localized: "내용", bundle: .localizedModule))
    }

    private var lengthNote: some View {
        HStack {
            if viewModel.isBodyTooShort {
                Text(String(
                    localized: "\(ReportDraft.bodyLengthRange.lowerBound)자 이상 적어 주세요.",
                    bundle: .localizedModule
                ))
                .appText(\.caption, color: \.danger)
            }
            Spacer()
            Text(String(localized: "\(viewModel.remainingLength)자 남음", bundle: .localizedModule))
                .appText(\.caption, color: viewModel.remainingLength < 0 ? \.danger : \.textSecondary)
                .monospacedDigit()
        }
        .padding(.horizontal, theme.spacing(\.xs))
    }

    private var submitButton: some View {
        VStack(spacing: theme.spacing(\.sm)) {
            AsyncButton {
                await viewModel.submit()
            } label: {
                Text(String(localized: "보내기", bundle: .localizedModule))
            }
            .buttonStyle(.appPrimary)
            .disabled(!viewModel.canSubmit && !viewModel.isSending)
            if viewModel.isCoolingDown {
                Text(String(
                    localized: "방금 보냈어요. \(Int(ReportViewModel.cooldown))초 뒤에 다시 보낼 수 있어요.",
                    bundle: .localizedModule
                ))
                .appText(\.caption, color: \.textSecondary)
            }
        }
    }

    // MARK: - 실패 문구

    private static func title(for failure: ReportError) -> String {
        switch failure {
        case .rateLimited:
            String(localized: "잠시 후 다시 보내 주세요", bundle: .localizedModule)
        case .network:
            String(localized: "인터넷에 연결되지 않았어요", bundle: .localizedModule)
        case .invalid, .server:
            String(localized: "신고를 보내지 못했어요", bundle: .localizedModule)
        }
    }

    private static func message(for failure: ReportError) -> String {
        switch failure {
        case .rateLimited:
            String(localized: "짧은 시간에 많이 보냈어요. 쓴 내용은 그대로 있어요.", bundle: .localizedModule)
        case .network:
            String(localized: "연결을 확인하고 다시 보내 주세요. 쓴 내용은 그대로 있어요.", bundle: .localizedModule)
        case .invalid:
            String(localized: "보낼 수 없는 글자가 있거나 나라를 확인할 수 없어요. 내용을 고쳐 다시 보내 주세요.", bundle: .localizedModule)
        case .server:
            String(localized: "잠시 후 다시 보내 주세요. 쓴 내용은 그대로 있어요.", bundle: .localizedModule)
        }
    }
}

// MARK: - 묶음

// 묶음을 `ReportView` 의 `some View` 함수로 조립하면 타입 이름이 화면 전체만큼 겹겹이 쌓인다.
// Debug 빌드는 그 타입을 실행 중에 이름으로 해석하는데, 중첩이 깊으면 해석하다 메인 스레드 스택이 넘친다
// (iPhone 12 mini 실기기에서 오류 신고 화면을 열면 EXC_BAD_ACCESS). 묶음마다 구조체로 나눠 중첩을 끊는다.

/// 제목이 붙은 입력 묶음.
private struct ReportSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(title)
                .appText(\.bodySmall, color: \.textSecondary)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}

/// 둥근 바탕 위에 줄을 쌓는 카드.
private struct ReportCard<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous))
    }
}

/// 카드 안의 한 줄. 줄 전체를 누를 수 있다.
private struct ReportRow<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing(\.md)) {
            content
        }
        .padding(.horizontal, theme.spacing(\.lg))
        .frame(minHeight: Layout.rowMinHeight)
        .contentShape(Rectangle())
    }
}

/// 신고 종류를 하나 고르는 카드.
private struct ReportCategoryCard: View {
    @Binding var selection: ReportCategory?

    @Environment(\.theme) private var theme

    var body: some View {
        ReportCard {
            ReportCategoryRow(category: .appProblem, selection: $selection)
            theme.colors.separator.frame(height: Layout.dividerHeight)
            ReportCategoryRow(category: .wrongInfo, selection: $selection)
        }
    }
}

/// 신고 종류 한 줄. 고른 줄에 체크 표시를 둔다.
private struct ReportCategoryRow: View {
    let category: ReportCategory
    @Binding var selection: ReportCategory?

    @Environment(\.theme) private var theme

    private var isSelected: Bool {
        selection == category
    }

    var body: some View {
        Button {
            selection = category
        } label: {
            ReportRow {
                Text(category.title)
                    .appText(\.bodyMedium, color: \.textPrimary)
                Spacer(minLength: theme.spacing(\.sm))
                if isSelected {
                    Image(.checkmark)
                        .appIcon(\.sm, weight: .semibold)
                        .appForeground(\.accent)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// 잘못된 정보의 나라를 고르는 줄. 누르면 나라 목록을 연다.
private struct ReportCountryRow: View {
    /// 고른 나라 이름. 고르지 않았으면 `nil`.
    let countryName: String?
    let pick: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        ReportCard {
            Button(action: pick) {
                ReportRow {
                    Text(countryName ?? String(localized: "선택 안 함", bundle: .localizedModule))
                        .appText(\.bodyMedium, color: countryName == nil ? \.textSecondary : \.textPrimary)
                    Spacer(minLength: theme.spacing(\.sm))
                    Image(.forward)
                        .appIcon(\.sm, weight: .semibold)
                        .appForeground(\.textTertiary)
                        .accessibilityHidden(true)
                }
            }
            .buttonStyle(.plain)
        }
    }
}

private extension ReportCategory {
    var title: String {
        switch self {
        case .appProblem:
            String(localized: "앱 문제", bundle: .localizedModule)
        case .wrongInfo:
            String(localized: "잘못된 정보", bundle: .localizedModule)
        }
    }
}

private enum Layout {
    static let sectionSpacing: CGFloat = 20
    static let cardRadius: CGFloat = 14
    static let rowMinHeight: CGFloat = 48
    static let dividerHeight: CGFloat = 1
    static let editorMinHeight: CGFloat = 180
}
