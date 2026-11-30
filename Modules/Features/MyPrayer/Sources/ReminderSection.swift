//
//  ReminderSection.swift
//  MyPrayer
//

import DesignSystem
import Domain
import SwiftUI
import UIKit

/// 기도 알림 섹션. 켜기 토글, 시간 행(최대 3개)과 삭제, 시간 추가.
///
/// 바꾸면 `ReminderViewModel` 이 저장하고 예약을 다시 맞추게 한다. 권한이 거부돼 있으면 시간 대신
/// iOS 설정으로 가는 안내 줄을 보여 준다.
struct ReminderSection: View {
    let viewModel: ReminderViewModel

    @Environment(\.theme) private var theme
    @Environment(\.calendar) private var calendar
    @Environment(\.openURL) private var openURL

    private var isOn: Binding<Bool> {
        Binding {
            viewModel.settings.isEnabled
        } set: { isOn in
            Task { await viewModel.setEnabled(isOn) }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(String(localized: "기도 알림", bundle: .localizedModule))
                .appText(\.bodySmall, color: \.textSecondary)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                Toggle(String(localized: "기도 알림 받기", bundle: .localizedModule), isOn: isOn)
                    .toggleStyle(.appSwitch)
                    .appText(\.bodyMedium, color: \.textPrimary)
                    .padding(.horizontal, theme.spacing(\.lg))
                    .padding(.vertical, theme.spacing(\.md))
                if viewModel.showsPermissionNotice {
                    VStack(spacing: 0) {
                        divider
                        permissionNotice
                    }
                    .transition(.rowAppearance)
                } else if viewModel.settings.isEnabled {
                    VStack(spacing: 0) {
                        // 행은 이른 순서로 놓이고 고정 식별자로 가린다. 시각을 바꿔 순서가 달라지면 그 행이 자리를 옮긴다.
                        ForEach(viewModel.rows) { row in
                            VStack(spacing: 0) {
                                divider
                                timeRow(row)
                                    // 같은 시각을 골라 거절되면 그 행만 새로 만들어 저장된 시각으로 되돌린다.
                                    .id(viewModel.revision(of: row.id))
                            }
                            .transition(.rowAppearance)
                        }
                        divider
                        addButton
                    }
                    .transition(.rowAppearance)
                }
            }
            .background(
                theme.colors.surface,
                in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
            )
            // 행이 나타나고 사라지는 동안 카드 밖으로 그려지지 않게 자른다.
            .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
            Text(
                String(
                    localized: "알림을 받고도 기도하지 못했다면 다음 알림 시간에 다시 알려드려요. 기도하면 그날 남은 알림은 울리지 않아요.",
                    bundle: .localizedModule
                )
            )
            .appText(\.caption, color: \.textSecondary)
            .padding(.horizontal, theme.spacing(\.xs))
        }
    }

    private var permissionNotice: some View {
        HStack {
            Text(String(localized: "알림 권한이 꺼져 있어요", bundle: .localizedModule))
                .appText(\.bodyMedium, color: \.textSecondary)
            Spacer()
            Button {
                guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return }
                openURL(url)
            } label: {
                Text(String(localized: "설정 열기", bundle: .localizedModule))
                    .appText(\.bodyMedium, color: \.accent)
                    .fontWeight(.medium)
                    .frame(minHeight: theme.metrics.minimumHitTarget)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, theme.spacing(\.lg))
        .padding(.vertical, theme.spacing(\.xs))
    }

    private func timeRow(_ row: ReminderViewModel.Row) -> some View {
        HStack {
            DatePicker(
                String(localized: "알림 시간", bundle: .localizedModule),
                selection: dateBinding(for: row),
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            Spacer()
            Button {
                Task { await viewModel.removeTime(ofRow: row.id) }
            } label: {
                Image(.remove)
                    .font(.title3)
                    .foregroundStyle(theme.colors.danger)
                    .frame(width: theme.metrics.minimumHitTarget, height: theme.metrics.minimumHitTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "알림 삭제", bundle: .localizedModule))
        }
        .padding(.leading, theme.spacing(\.lg))
        .padding(.trailing, theme.spacing(\.xs))
        .padding(.vertical, theme.spacing(\.xs))
    }

    private var addButton: some View {
        Button {
            Task { await viewModel.addTime() }
        } label: {
            Text(
                viewModel.settings.canAddTime
                    ? String(localized: "+ 알림 시간 추가", bundle: .localizedModule)
                    : String(localized: "알림 시간 추가 (최대 3개)", bundle: .localizedModule)
            )
            .appText(\.bodyMedium, color: viewModel.settings.canAddTime ? \.accent : \.textDisabled)
            .fontWeight(.medium)
            .frame(maxWidth: .infinity, minHeight: Layout.addHeight, alignment: .leading)
            .padding(.horizontal, theme.spacing(\.lg))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.settings.canAddTime)
    }

    private var divider: some View {
        theme.colors.separator.frame(height: Layout.dividerHeight)
    }

    /// `DatePicker` 는 `Date` 를 다루므로 시·분과 오늘 날짜를 오간다.
    private func dateBinding(for row: ReminderViewModel.Row) -> Binding<Date> {
        Binding {
            calendar.date(from: DateComponents(hour: row.time.hour, minute: row.time.minute)) ?? .now
        } set: { date in
            let components = calendar.dateComponents([.hour, .minute], from: date)
            guard let picked = ReminderTime(hour: components.hour ?? 0, minute: components.minute ?? 0) else { return }
            Task { await viewModel.setTime(picked, forRow: row.id) }
        }
    }
}

private extension AnyTransition {
    /// 알림 행이 나타나고 사라질 때. 위에서 살짝 내려오며 나타나고, 사라질 때는 흐려지기만 한다.
    static var rowAppearance: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(y: -Layout.rowInsertionOffset)),
            removal: .opacity
        )
    }
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    static let rowInsertionOffset: CGFloat = 8
    static let addHeight: CGFloat = 48
    static let dividerHeight: CGFloat = 1
}

#if DEBUG
    #Preview {
        ReminderSection(viewModel: ReminderViewModel(controller: PreviewReminderController()))
            .appPreview()
    }
#endif
