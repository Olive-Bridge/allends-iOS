//
//  AppContainer+Settings.swift
//  AllEnds
//

import Domain
import Foundation
import Navigation
import Settings
import SettingsInterface
import SwiftUI
import UIKit

extension AppContainer {
    /// Settings 탭의 루트 화면.
    func makeSettingsView(router: any Routing) -> SettingsView {
        SettingsView(
            viewModel: SettingsViewModel(
                appVersion: Self.appVersion,
                configRepository: configRepository,
                reportSentNotice: reportSentNotice,
                preferences: preferences
            ),
            router: router
        )
    }

    /// `SettingsRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: SettingsRoute, router: any Routing) -> some View {
        switch route {
        case .main:
            makeSettingsView(router: router)
        case .language:
            LanguageSelectionView(viewModel: LanguageSelectionViewModel(preferences: preferences))
        case .report:
            ReportView(
                viewModel: ReportViewModel(
                    reportRepository: reportRepository,
                    countryRepository: countryRepository,
                    sentNotice: reportSentNotice,
                    now: { Date() }
                ),
                router: router
            )
        case .privacyPolicy:
            PrivacyPolicyView(language: preferences.language)
        }
    }

    /// 신고에 붙는 앱·기기 정보. 앱 버전, iOS 버전, 하드웨어 식별자(`iPhone17,1`)다.
    static func makeReportDevice() -> ReportDevice {
        ReportDevice(
            appVersion: appVersion,
            osVersion: UIDevice.current.systemVersion,
            deviceModel: hardwareModel
        )
    }

    /// `utsname.machine`. 시뮬레이터에서는 흉내 내는 기기의 식별자(`SIMULATOR_MODEL_IDENTIFIER`)를 쓴다.
    private static var hardwareModel: String {
        if let simulated = ProcessInfo.processInfo.environment[EnvironmentKey.simulatorModel] {
            return simulated
        }
        var system = utsname()
        uname(&system)
        return withUnsafeBytes(of: &system.machine) { buffer in
            // 커널이 채우는 ASCII 식별자라 실패하지 않는다. 실패하면 서버가 빈 값을 거절한다(422).
            String(bytes: buffer.prefix { $0 != 0 }, encoding: .utf8) ?? ""
        }
    }
}

private enum EnvironmentKey {
    static let simulatorModel = "SIMULATOR_MODEL_IDENTIFIER"
}
