//
//  Notice.swift
//  Domain
//

import Foundation

/// 서버 공지.
public struct Notice: Hashable, Sendable, Identifiable {
    public let id: Int
    public let title: String
    public let body: String
    /// 자세히 보기 링크.
    public let url: URL?
    /// 사용자가 닫을 수 있는지. `false` 면 기간이 끝날 때까지 보인다.
    public let isDismissible: Bool
    public let startsAt: Date
    /// 끝나는 시각(포함하지 않음). 없으면 계속 보인다.
    public let endsAt: Date?

    public init(id: Int, title: String, body: String, url: URL?, isDismissible: Bool, startsAt: Date, endsAt: Date?) {
        self.id = id
        self.title = title
        self.body = body
        self.url = url
        self.isDismissible = isDismissible
        self.startsAt = startsAt
        self.endsAt = endsAt
    }

    /// `now` 가 공지 기간 안인지.
    public func isActive(at now: Date) -> Bool {
        startsAt <= now && endsAt.map { now < $0 } ?? true
    }
}
