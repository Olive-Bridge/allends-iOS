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
                section(String(localized: "종류", bundle: .module)) {
                    categoryCard
                }
                if viewModel.category == .wrongInfo {
                    section(String(localized: "나라 (선택)", bundle: .module)) {
                        countryRow
                    }
                }
                section(String(localized: "내용", bundle: .module)) {
                    editor
                    lengthNote
                }
                Text(String(
                    localized: "앱 버전·iOS 버전·기기 모델·언어가 함께 전송돼요. 개인정보는 보내지 않아요.",
                    bundle: .module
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
        .navigationTitle(String(localized: "오류 신고", bundle: .module))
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
                    .accessibilityLabel(String(localized: "뒤로", bundle: .module))
                }
            }
            // 키보드가 보내기 버튼을 가리므로 키보드 위에 닫기 버튼을 둔다.
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(String(localized: "완료", bundle: .module)) {
                    isEditing = false
                }
            }
        }
        .sheet(isPresented: $isPickingCountry) {
            ReportCountryPicker(countries: viewModel.countries, selection: $viewModel.iso2)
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

    private var categoryCard: some View {
        card {
            categoryRow(.appProblem)
            divider
            categoryRow(.wrongInfo)
        }
    }

    private func categoryRow(_ category: ReportCategory) -> some View {
        let isSelected = viewModel.category == category
        return Button {
            viewModel.category = category
        } label: {
            row {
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

    private var countryRow: some View {
        card {
            Button {
                isPickingCountry = true
            } label: {
                row {
                    Text(selectedCountryName ?? String(localized: "선택 안 함", bundle: .module))
                        .appText(\.bodyMedium, color: selectedCountryName == nil ? \.textSecondary : \.textPrimary)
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
                    Text(String(localized: "어떤 문제가 있었는지 적어 주세요.", bundle: .module))
                        .appText(\.bodyLarge, color: \.textTertiary)
                        .padding(.horizontal, theme.spacing(\.md))
                        .padding(.vertical, theme.spacing(\.md))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityLabel(String(localized: "내용", bundle: .module))
    }

    private var lengthNote: some View {
        HStack {
            if viewModel.isBodyTooShort {
                Text(String(
                    localized: "\(ReportDraft.bodyLengthRange.lowerBound)자 이상 적어 주세요.",
                    bundle: .module
                ))
                .appText(\.caption, color: \.danger)
            }
            Spacer()
            Text(String(localized: "\(viewModel.remainingLength)자 남음", bundle: .module))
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
                Text(String(localized: "보내기", bundle: .module))
            }
            .buttonStyle(.appPrimary)
            .disabled(!viewModel.canSubmit && !viewModel.isSending)
            if viewModel.isCoolingDown {
                Text(String(
                    localized: "방금 보냈어요. \(Int(ReportViewModel.cooldown))초 뒤에 다시 보낼 수 있어요.",
                    bundle: .module
                ))
                .appText(\.caption, color: \.textSecondary)
            }
        }
    }

    // MARK: - 묶음

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(title)
                .appText(\.bodySmall, color: \.textSecondary)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func card(@ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous))
    }

    private func row(@ViewBuilder content: () -> some View) -> some View {
        HStack(spacing: theme.spacing(\.md)) {
            content()
        }
        .padding(.horizontal, theme.spacing(\.lg))
        .frame(minHeight: Layout.rowMinHeight)
        .contentShape(Rectangle())
    }

    private var divider: some View {
        theme.colors.separator.frame(height: Layout.dividerHeight)
    }

    // MARK: - 실패 문구

    private static func title(for failure: ReportError) -> String {
        switch failure {
        case .rateLimited:
            String(localized: "잠시 후 다시 보내 주세요", bundle: .module)
        case .network:
            String(localized: "인터넷에 연결되지 않았어요", bundle: .module)
        case .invalid, .server:
            String(localized: "신고를 보내지 못했어요", bundle: .module)
        }
    }

    private static func message(for failure: ReportError) -> String {
        switch failure {
        case .rateLimited:
            String(localized: "짧은 시간에 많이 보냈어요. 쓴 내용은 그대로 있어요.", bundle: .module)
        case .network:
            String(localized: "연결을 확인하고 다시 보내 주세요. 쓴 내용은 그대로 있어요.", bundle: .module)
        case .invalid:
            String(localized: "보낼 수 없는 글자가 있거나 나라를 확인할 수 없어요. 내용을 고쳐 다시 보내 주세요.", bundle: .module)
        case .server:
            String(localized: "잠시 후 다시 보내 주세요. 쓴 내용은 그대로 있어요.", bundle: .module)
        }
    }
}

private extension ReportCategory {
    var title: String {
        switch self {
        case .appProblem:
            String(localized: "앱 문제", bundle: .module)
        case .wrongInfo:
            String(localized: "잘못된 정보", bundle: .module)
        }
    }
}

private enum Layout {
    static let sectionSpacing: CGFloat = 24
    static let cardRadius: CGFloat = 14
    static let rowMinHeight: CGFloat = 52
    static let dividerHeight: CGFloat = 1
    static let editorMinHeight: CGFloat = 180
}
