//
//  ReminderTimeButton.swift
//  MyPrayer
//

import DesignSystem
import SwiftUI

/// 알림 시각 버튼. 누르면 시각을 고르는 휠을 팝오버로 연다.
///
/// compact `DatePicker` 는 글꼴을 바꿀 수 없어(시스템 17pt) 다른 행 글자보다 커 보인다.
/// 그래서 시각은 앱 글자(bodyMedium)로 직접 그리고, 고르기는 같은 모양의 휠 팝오버로 한다.
struct ReminderTimeButton: View {
    @Binding var time: Date

    @Environment(\.theme) private var theme
    @State private var isPicking = false

    var body: some View {
        Button {
            isPicking = true
        } label: {
            Text(time.formatted(.dateTime.hour().minute().locale(AppLocalization.locale)))
                .appText(\.bodyMedium, color: \.textPrimary)
                .monospacedDigit()
                .padding(.horizontal, theme.spacing(\.md))
                .padding(.vertical, theme.spacing(\.sm))
                .background(theme.colors.surfaceMuted, in: Capsule())
                .frame(minHeight: theme.metrics.minimumHitTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(String(localized: "알림 시간", bundle: .localizedModule))
        .accessibilityValue(time.formatted(.dateTime.hour().minute().locale(AppLocalization.locale)))
        .popover(isPresented: $isPicking) {
            DatePicker(
                String(localized: "알림 시간", bundle: .localizedModule),
                selection: $time,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .padding(.horizontal, theme.spacing(\.lg))
            // iPhone 에서도 시트가 아니라 버튼 옆 팝오버로 연다(이전 compact 피커와 같은 모양).
            .presentationCompactAdaptation(.popover)
        }
    }
}
