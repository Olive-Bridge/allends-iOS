//
//  UpdatePolicy.swift
//  Domain
//

import Foundation

/// 서버가 정한 업데이트 정책.
public struct UpdatePolicy: Hashable, Sendable {
    public let minimumVersion: AppVersion
    public let latestVersion: AppVersion
    /// App Store 페이지.
    public let storeURL: URL

    public init(minimumVersion: AppVersion, latestVersion: AppVersion, storeURL: URL) {
        self.minimumVersion = minimumVersion
        self.latestVersion = latestVersion
        self.storeURL = storeURL
    }

    /// `current` 가 최소 버전보다 낮으면 강제, 최신 버전보다 낮으면 권장.
    public func requirement(for current: AppVersion) -> UpdateRequirement {
        if current < minimumVersion {
            return .required
        }
        if current < latestVersion {
            return .recommended
        }
        return .none
    }
}
