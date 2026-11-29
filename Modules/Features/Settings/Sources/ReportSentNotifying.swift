//
//  ReportSentNotifying.swift
//  Settings
//

/// 신고 화면이 보냈다고 남기고, 돌아간 설정 화면이 한 번 꺼낸다. 구현은 `ReportSentNotice`.
@MainActor
public protocol ReportSentNotifying: AnyObject {
    /// 신고를 보냈다고 남긴다.
    func post()
    /// 남은 알림이 있으면 `true` 를 한 번 돌려주고 지운다.
    func take() -> Bool
}
