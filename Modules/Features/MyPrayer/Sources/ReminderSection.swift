//
//  ReminderSection.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 기도 알림 섹션. 켜기 토글, 시간 행(최대 3개)과 삭제, 시간 추가.
///
/// 지금은 화면 안 상태만 바꾼다. 알림 예약은 기능 단계에서 붙인다.
struct ReminderSection: View {
    @State private var isOn = true
    @State private var times: [ReminderTime] = ReminderTimes.initial

    @Environment(\.theme) private var theme
    @Environment(\.calendar) private var calendar

    private var isFull: Bool {
        times.count >= ReminderTimes.maximumCount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.sm)) {
            Text(String(localized: "기도 알림", bundle: .module))
                .appText(\.bodySmall, color: \.textSecondary)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                Toggle(String(localized: "기도 알림 받기", bundle: .module), isOn: $isOn.animation())
                    .toggleStyle(.appSwitch)
                    .appText(\.bodyMedium, color: \.textPrimary)
                    .padding(.horizontal, theme.spacing(\.lg))
                    .padding(.vertical, theme.spacing(\.md))
                if isOn {
                    ForEach($times) { $time in
                        divider
                        timeRow(time: $time)
                    }
                    divider
                    addButton
                }
            }
            .background(
                theme.colors.surface,
                in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
            )
            Text(
                String(
                    localized: "알림을 받고도 기도하지 못했다면 다음 알림 시간에 다시 알려드려요. 기도하면 그날 남은 알림은 울리지 않아요.",
                    bundle: .module
                )
            )
            .appText(\.caption, color: \.textSecondary)
            .padding(.horizontal, theme.spacing(\.xs))
        }
    }

    private func timeRow(time: Binding<ReminderTime>) -> some View {
        HStack {
            DatePicker(
                String(localized: "알림 시간", bundle: .module),
                selection: dateBinding(for: time),
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            Spacer()
            Button {
                let id = time.wrappedValue.id
                withAnimation { times.removeAll { $0.id == id } }
            } label: {
                Image(systemName: Symbol.remove)
                    .font(.title3)
                    .foregroundStyle(theme.colors.danger)
                    .frame(width: theme.metrics.minimumHitTarget, height: theme.metrics.minimumHitTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "알림 삭제", bundle: .module))
        }
        .padding(.leading, theme.spacing(\.lg))
        .padding(.trailing, theme.spacing(\.xs))
        .padding(.vertical, theme.spacing(\.xs))
    }

    private var addButton: some View {
        Button {
            withAnimation { addTime() }
        } label: {
            Text(
                isFull
                    ? String(localized: "알림 시간 추가 (최대 3개)", bundle: .module)
                    : String(localized: "+ 알림 시간 추가", bundle: .module)
            )
            .appText(\.bodyMedium, color: isFull ? \.textDisabled : \.accent)
            .fontWeight(.medium)
            .frame(maxWidth: .infinity, minHeight: Layout.addHeight, alignment: .leading)
            .padding(.horizontal, theme.spacing(\.lg))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isFull)
    }

    private var divider: some View {
        theme.colors.separator.frame(height: Layout.dividerHeight)
    }

    /// `DatePicker` 는 `Date` 를 다루므로 시·분과 오늘 날짜를 오간다.
    private func dateBinding(for time: Binding<ReminderTime>) -> Binding<Date> {
        Binding {
            calendar.date(from: time.wrappedValue.components) ?? .now
        } set: { date in
            time.wrappedValue.components = calendar.dateComponents([.hour, .minute], from: date)
        }
    }

    private func addTime() {
        guard !isFull else { return }
        let used = Set(times.map(\.components))
        let next = ReminderTimes.extras.first { !used.contains($0) } ?? ReminderTimes.extras[0]
        times.append(ReminderTime(hour: next.hour ?? 0, minute: next.minute ?? 0))
    }
}

/// 알림 시간 기본값. 시안 `MyPrayer` 대지의 값이다.
private enum ReminderTimes {
    static let maximumCount = 3
    static let initial = [
        ReminderTime(hour: 7, minute: 0),
        ReminderTime(hour: 12, minute: 30),
        ReminderTime(hour: 21, minute: 0),
    ]
    /// 추가할 때 차례로 고르는 시간.
    static let extras = [time(6, 0), time(15, 0), time(22, 0)]

    private static func time(_ hour: Int, _ minute: Int) -> DateComponents {
        DateComponents(hour: hour, minute: minute)
    }
}

private enum Symbol {
    /// AppIcon 에 아직 없다.
    static let remove = "minus.circle"
}

private enum Layout {
    static let cornerRadius: CGFloat = 14
    static let addHeight: CGFloat = 48
    static let dividerHeight: CGFloat = 1
}

#Preview {
    ReminderSection()
        .appPreview()
}
