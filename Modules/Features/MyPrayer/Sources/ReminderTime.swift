//
//  ReminderTime.swift
//  MyPrayer
//

import Foundation

/// 기도 알림 시간 한 개. 행을 지우거나 순서가 바뀌어도 SwiftUI 가 같은 행으로 알아보도록 고유 id 를 둔다.
struct ReminderTime: Identifiable, Equatable {
    let id = UUID()
    /// 시·분만 쓴다.
    var components: DateComponents

    init(hour: Int, minute: Int) {
        components = DateComponents(hour: hour, minute: minute)
    }
}
