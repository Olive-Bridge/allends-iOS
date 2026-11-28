//
//  AllEndsApp.swift
//  AllEnds
//

import DesignSystem
import SwiftUI

@main
struct AllEndsApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    private let container = AppContainer(configuration: .fromMainBundle())

    var body: some Scene {
        WindowGroup {
            RootView(container: container, router: appDelegate.router)
                .theme(.standard)
                .onOpenURL { appDelegate.router.handle($0) }
                // 첫 실행과 백그라운드에서 돌아올 때 설정과 하루치를 뒤에서 받는다. 백그라운드 갱신은 아직 없다.
                .onChange(of: scenePhase, initial: true) { _, phase in
                    container.activationRefresher.scenePhaseChanged(to: phase)
                }
        }
    }
}
