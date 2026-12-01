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
            // 업데이트·공지 카드와 반투명한 바탕이 탭과 시트를 모두 덮는다. 뜰 때 열린 모달은 닫는다(`AppDelegate.gateDidChange`).
            ZStack {
                RootView(container: container, router: appDelegate.router)
                AppGateView(gate: container.gateViewModel.gate) { container.gateViewModel.dismiss() }
            }
            // 화면 문구는 그릴 때 찾으므로, 언어를 바꾸면 모든 화면을 새 언어로 다시 만든다.
            // 탭·내비게이션 상태는 라우터에 있어 그대로 남는다.
            .id(container.preferences.language)
            .appDismissesKeyboardOnTap()
            .theme(.standard(for: container.preferences.language))
            .appTextSize(container.preferences.textSize.dynamicTypeSize)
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
            // 처음 나타날 때 저장된 마지막 설정으로 업데이트·공지를 판정한다. 그 뒤에 막을지 정해 미룬 링크를 연다.
            // 알림 권한 창이 강제 업데이트 위에 뜨지 않게, 앱을 막지 않을 때 권한을 묻고 기도 알림을 예약한다.
            .task {
                await container.gateViewModel.start()
                appDelegate.gateDidChange(to: container.gateViewModel.gate, whenUnblocked: startReminders)
            }
            .onChange(of: container.gateViewModel.gate) { _, gate in
                appDelegate.gateDidChange(to: gate, whenUnblocked: startReminders)
            }
            // 오늘 지난 알림을 빼고 14일 치를 다시 채우고, 공지 기간이 끝났는지 다시 본다.
            // 다른 화면처럼 활성화·자정 시점을 이 수정자 하나로 건다.
            .onDeviceDayRefresh {
                container.gateViewModel.reevaluate()
                await container.reminderCoordinator.reschedule()
            }
        }
    }
}

private extension AllEndsApp {
    /// 두 번째부터 `start()` 는 아무것도 하지 않는다.
    func startReminders() {
        let reminders = container.reminderCoordinator
        Task { await reminders.start() }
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
