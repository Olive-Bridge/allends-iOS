//
//  ReportDevice.swift
//  Domain
//

/// 신고에 자동으로 붙는 앱·기기 정보. App 이 실행할 때 한 번 만들어 넣는다.
///
/// 개인을 알아볼 수 있는 값은 담지 않는다. 기기 모델은 `iPhone17,1` 같은 하드웨어 식별자다.
public struct ReportDevice: Equatable, Sendable {
    /// `CFBundleShortVersionString`(예: `1.0.0`).
    public let appVersion: String
    /// `UIDevice.systemVersion`(예: `17.5`).
    public let osVersion: String
    /// `utsname.machine`(예: `iPhone17,1`). 시뮬레이터는 `arm64` 다.
    public let deviceModel: String

    public init(appVersion: String, osVersion: String, deviceModel: String) {
        self.appVersion = appVersion
        self.osVersion = osVersion
        self.deviceModel = deviceModel
    }
}
