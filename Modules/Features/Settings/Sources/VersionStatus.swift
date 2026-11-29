//
//  VersionStatus.swift
//  Settings
//

import Domain
import Foundation

/// 설정의 앱 버전 줄이 보일 상태. 서버 업데이트 정책(`GET /v1/config`)의 최신 버전과 설치 버전을 비교한다.
enum VersionStatus: Equatable {
    /// 최신 버전보다 낮다. 줄 전체가 App Store 를 연다.
    case updateAvailable(current: String, latest: String, storeURL: URL)
    /// 최신 버전과 같거나 높다.
    case upToDate(current: String)
    /// 정책이 없거나(설정을 아직 받지 않음 포함) 설치 버전을 해석하지 못했다. 현재 버전만 보인다.
    case unknown(current: String)

    /// - Parameter installed: 설치된 앱 버전(`CFBundleShortVersionString`).
    static func make(installed: String, config: AppConfig?) -> VersionStatus {
        guard let policy = config?.update, let version = AppVersion(string: installed) else {
            return .unknown(current: installed)
        }
        guard version < policy.latestVersion else {
            return .upToDate(current: installed)
        }
        return .updateAvailable(
            current: installed,
            latest: displayString(policy.latestVersion),
            storeURL: policy.storeURL
        )
    }

    /// 화면에 보일 버전. `AppVersion` 은 끝의 0을 지우므로(1.1.0 → "1.1") 세 자리까지 0을 채운다.
    /// 설치 버전(`CFBundleShortVersionString`)과 App Store 의 표기가 세 자리라 같은 줄에서 표기를 맞춘다.
    private static func displayString(_ version: AppVersion) -> String {
        var parts = version.description.split(separator: Display.separator).map(String.init)
        while parts.count < Display.minimumComponents {
            parts.append(Display.zero)
        }
        return parts.joined(separator: String(Display.separator))
    }
}

private enum Display {
    static let separator: Character = "."
    static let minimumComponents = 3
    static let zero = "0"
}
