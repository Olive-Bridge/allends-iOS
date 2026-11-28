//
//  Components.Schemas.ConfigResponse+Domain.swift
//  Data
//

import Domain
import Foundation
import Networking

extension Components.Schemas.ConfigResponse {
    /// 주소를 해석하지 못한 공지는 뺀다. 공지 하나 때문에 업데이트 정책(강제 업데이트 포함)을 잃지 않게 하기 위해서다.
    /// 뺀 공지가 있는지는 부르는 쪽이 `notices.count` 와 비교해 보고한다.
    ///
    /// - Throws: 업데이트 정책의 버전·주소를 해석하지 못하면 `.invalidData`.
    func toDomain() throws(ConfigError) -> AppConfig {
        var policy: UpdatePolicy?
        if let update {
            guard
                let minimum = AppVersion(string: update.minVersion),
                let latest = AppVersion(string: update.latestVersion),
                let storeURL = ServerValueParser.url(update.storeUrl)
            else {
                throw .invalidData
            }
            policy = UpdatePolicy(minimumVersion: minimum, latestVersion: latest, storeURL: storeURL)
        }
        var mapped: [Notice] = []
        for notice in notices {
            var link: URL?
            if let url = notice.url {
                guard let parsed = ServerValueParser.url(url) else {
                    continue
                }
                link = parsed
            }
            mapped.append(Notice(
                id: notice.id,
                title: notice.title,
                body: notice.body,
                url: link,
                isDismissible: notice.dismissible,
                startsAt: notice.startsAt,
                endsAt: notice.endsAt
            ))
        }
        return AppConfig(update: policy, notices: mapped)
    }
}
