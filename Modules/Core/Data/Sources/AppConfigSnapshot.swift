//
//  AppConfigSnapshot.swift
//  Data
//

import Domain
import Foundation

/// `AppConfig` 의 저장 형식. Joshua Project 수치가 없어 정리 대상이 아니다.
struct AppConfigSnapshot: Codable, Sendable {
    struct Update: Codable, Sendable {
        let minimumVersion: String
        let latestVersion: String
        let storeURL: URL
    }

    struct Notice: Codable, Sendable {
        let id: Int
        let title: String
        let body: String
        let url: URL?
        let isDismissible: Bool
        let startsAt: Date
        let endsAt: Date?
    }

    let update: Update?
    let notices: [Notice]

    init(_ config: AppConfig) {
        update = config.update.map {
            Update(
                minimumVersion: $0.minimumVersion.description,
                latestVersion: $0.latestVersion.description,
                storeURL: $0.storeURL
            )
        }
        notices = config.notices.map {
            Notice(
                id: $0.id,
                title: $0.title,
                body: $0.body,
                url: $0.url,
                isDismissible: $0.isDismissible,
                startsAt: $0.startsAt,
                endsAt: $0.endsAt
            )
        }
    }

    /// 버전 문자열을 해석하지 못하면 `nil`.
    func toDomain() -> AppConfig? {
        var policy: UpdatePolicy?
        if let update {
            guard
                let minimum = AppVersion(string: update.minimumVersion),
                let latest = AppVersion(string: update.latestVersion)
            else {
                return nil
            }
            policy = UpdatePolicy(minimumVersion: minimum, latestVersion: latest, storeURL: update.storeURL)
        }
        return AppConfig(update: policy, notices: notices.map {
            Domain.Notice(
                id: $0.id,
                title: $0.title,
                body: $0.body,
                url: $0.url,
                isDismissible: $0.isDismissible,
                startsAt: $0.startsAt,
                endsAt: $0.endsAt
            )
        })
    }
}
