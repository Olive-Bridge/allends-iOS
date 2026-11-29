//
//  AllEndsApp.swift
//  AllEnds
//

import DesignSystem
import Domain
import SwiftUI

@main
struct AllEndsApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    private let container = AppContainer(configuration: .fromMainBundle())

    var body: some Scene {
        WindowGroup {
            RootView(container: container, router: appDelegate.router)
                .theme(.standard(for: container.preferences.language))
                .environment(\.locale, Locale(identifier: container.preferences.language.rawValue))
                .preferredColorScheme(container.preferences.appearance.colorScheme)
                .onOpenURL { appDelegate.router.handle($0) }
                // 첫 실행과 백그라운드에서 돌아올 때 설정과 하루치를 뒤에서 받는다. 백그라운드 갱신은 아직 없다.
                .onChange(of: scenePhase, initial: true) { _, phase in
                    container.activationRefresher.scenePhaseChanged(to: phase)
                    // 지난번에 구독하지 못했으면 다시 맞춘다. 같은 토픽이면 아무것도 부르지 않는다.
                    if phase == .active {
                        Task { await container.emergencyTopicSubscriber.sync() }
                    }
                }
                // 처음 나타날 때 알림 권한을 묻고 기도 알림을 예약한다.
                .task { await container.reminderCoordinator.start() }
                // 오늘 지난 알림을 빼고 14일 치를 다시 채운다. 다른 화면처럼 활성화·자정 시점을 이 수정자 하나로 건다.
                .onDeviceDayRefresh { await container.reminderCoordinator.reschedule() }
        }
    }
}

private extension Theme {
    /// 앱 언어에 맞는 제목 서체의 기본 테마. 간체·번체는 한자 모양이 달라 서체를 바꾼다.
    static func standard(for language: AppLanguage) -> Theme {
        var theme = Theme.standard
        theme.typography.provider = AppFontProvider(serifScript: language.serifScript)
        return theme
    }
}

private extension AppLanguage {
    var serifScript: SerifScript {
        switch self {
        case .simplifiedChinese: .simplifiedChinese
        case .traditionalChinese: .traditionalChinese
        case .korean, .english, .spanish, .portuguese, .french: .korean
        }
    }
}

private extension AppearanceMode {
    /// `nil` 이면 기기 설정을 따른다.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
