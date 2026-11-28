//
//  FirebaseBootstrap.swift
//  AllEnds
//

import FirebaseAnalytics
import FirebaseCore
import FirebaseCrashlytics
import Foundation

/// Firebase 를 초기화할 수 있을 때만 초기화한다.
///
/// - Release: 설정 파일이 있으면 모두 켠다(Crashlytics, Analytics, Messaging).
/// - Debug: 설정 파일이 있으면 켜되 Crashlytics·Analytics 수집은 끈다. 개발 앱(`.dev`)에서 FCM 푸시를 받기 위해서다.
///   진단과 이벤트는 로그로만 남긴다(`AppContainer.makeDiagnosticSink`, `makeEventTracker`).
/// - 단위 테스트 실행 중: 켜지 않는다. 테스트 호스트가 Firebase 와 통신하지 않게 한다.
/// - 설정 파일이 없으면 `FirebaseApp.configure()` 가 크래시하므로 건너뛴다(CI 가 이 경우다).
///
/// 설정 파일은 빌드 설정마다 `App/Firebase/<Debug|Release>/` 에 두고, 빌드 스크립트가 앱에 넣는다.
enum FirebaseBootstrap {
    enum Decision: Equatable {
        /// 모두 켠다(Release).
        case configure
        /// Firebase 는 켜고 Crashlytics·Analytics 수집은 끈다(Debug). Messaging 만 쓴다.
        case configureMessagingOnly
        case skipTests
        case skipMissingConfigFile
    }

    /// 초기화 여부를 정한다. 판정만 분리해 테스트한다.
    static func decision(isDebug: Bool, isRunningTests: Bool, hasConfigFile: Bool) -> Decision {
        if isRunningTests {
            return .skipTests
        }
        guard hasConfigFile else {
            return .skipMissingConfigFile
        }
        return isDebug ? .configureMessagingOnly : .configure
    }

    /// 조건이 맞으면 Firebase 를 초기화한다. `FirebaseApp.configure()` 는 메인 스레드에서 불러야 한다.
    ///
    /// - Returns: 내린 결정. 건너뛴 이유는 호출부가 로그로 남긴다.
    @MainActor
    static func configureIfAvailable(bundle: Bundle = .main, processInfo: ProcessInfo = .processInfo) -> Decision {
        #if DEBUG
            let isDebug = true
        #else
            let isDebug = false
        #endif
        let decision = decision(
            isDebug: isDebug,
            isRunningTests: processInfo.environment[Environment.xcTestConfiguration] != nil,
            hasConfigFile: bundle.path(forResource: ConfigFile.name, ofType: ConfigFile.type) != nil
        )
        switch decision {
        case .configure:
            FirebaseApp.configure()
        case .configureMessagingOnly:
            FirebaseApp.configure()
            // 두 설정은 기기에 저장된다. 개발 앱은 번들 ID 가 달라 정식 앱의 설정에 영향을 주지 않는다.
            Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(false)
            Analytics.setAnalyticsCollectionEnabled(false)
        case .skipTests, .skipMissingConfigFile:
            break
        }
        return decision
    }
}

private enum ConfigFile {
    static let name = "GoogleService-Info"
    static let type = "plist"
}

private enum Environment {
    /// XCTest·Swift Testing 이 테스트 호스트 앱을 띄울 때 넣는 환경 변수.
    static let xcTestConfiguration = "XCTestConfigurationFilePath"
}
