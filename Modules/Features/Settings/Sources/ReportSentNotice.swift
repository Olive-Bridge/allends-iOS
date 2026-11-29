//
//  ReportSentNotice.swift
//  Settings
//

/// 신고 화면이 보냈다고 남기면, 돌아간 설정 화면이 한 번 꺼내 토스트를 띄운다.
///
/// 신고 화면은 보내면 바로 닫히므로 토스트는 이전 화면이 띄운다. App 이 하나를 만들어 두 ViewModel 에 넣는다.
/// 전송 시각 저장과 상관없이 전달된다.
@MainActor
public final class ReportSentNotice: ReportSentNotifying {
    private var isPending = false

    public init() {}

    public func post() {
        isPending = true
    }

    public func take() -> Bool {
        defer { isPending = false }
        return isPending
    }
}
