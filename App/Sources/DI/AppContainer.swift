//
//  AppContainer.swift
//  AllEnds
//

import Diagnostics
import FeatureFlags
import Foundation
import Networking
import os
import Tracking

/// 앱의 조립 지점(composition root).
///
/// 구현 타입(`APIClientFactory`,
/// `DiagnosticReporter`, `CrashlyticsDiagnosticSink`, `LoggerDiagnosticSink`, `NetworkBreadcrumbAdapter`,
/// `FirebaseEventTracker`, `LoggerEventTracker`, `DefaultFeatureFlagProvider`)을
/// 아는 곳은 여기뿐이다.
/// 피처는 Domain 프로토콜만 받는다. 피처별 화면 생성은 `AppContainer+<Feature>.swift` 에 둔다.
@MainActor
final class AppContainer {
    /// 생성된 API 클라이언트. 기능 구현 때 Data 의 Repository 에 넘기고, 피처는 Domain 프로토콜만 받는다.
    let apiClient: any APIProtocol
    /// Repository 가 함께 쓰는 실패 보고기. 같은 실패의 중복 억제를 앱 전체에서 공유한다.
    let diagnosticReporter: any DiagnosticReporting
    /// 피처에 넘길 이벤트 기록기. 앱 전체에서 하나를 쓴다.
    let eventTracker: any EventTracking
    /// 피처에 넘길 플래그 제공자. 앱 전체에서 하나를 쓴다.
    let featureFlags: any FeatureFlagProviding

    /// 앱 수명 동안 하나만 둔다. 설정(타임아웃 등)은 `APIClientFactory.makeSession()` 이 정한다.
    private let session: URLSession

    init(configuration: AppConfiguration) {
        // 이 컨테이너는 didFinishLaunching 보다 먼저 만들어진다. 싱크를 고르기 전에 초기화해야 한다.
        let firebaseDecision = FirebaseBootstrap.configureIfAvailable()

        guard let bundleIdentifier = Bundle.main.bundleIdentifier else {
            preconditionFailure("번들 ID 가 없습니다. 로그 subsystem 을 정할 수 없습니다.")
        }

        let diagnosticSink = Self.makeDiagnosticSink(
            firebaseDecision: firebaseDecision,
            logger: Logger(subsystem: bundleIdentifier, category: LogCategory.diagnostics)
        )
        diagnosticReporter = DiagnosticReporter(sink: diagnosticSink)
        eventTracker = Self.makeEventTracker(
            firebaseDecision: firebaseDecision,
            logger: Logger(subsystem: bundleIdentifier, category: LogCategory.tracking)
        )
        // 원격 설정은 Firebase Remote Config 가 아니라 자체 서버의 `GET /v1/config` 를 쓰기로 했다(업데이트 정책·공지).
        // 그 연결은 기능 구현 때 만든다. 그때까지 플래그는 코드에 선언한 기본값만 쓴다.
        featureFlags = DefaultFeatureFlagProvider()

        session = APIClientFactory.makeSession()
        apiClient = APIClientFactory.make(
            baseURL: configuration.apiBaseURL,
            session: session,
            logSubsystem: bundleIdentifier,
            activityObserver: NetworkBreadcrumbAdapter(recorder: diagnosticSink)
        )
    }

    /// Firebase 를 모두 켰으면(Release) Crashlytics 로, 아니면 로그로만 남긴다. 그 이유를 로그로 남긴다.
    ///
    /// Release 에서 실제로 수집되는지가 이 분기로 정해지므로 테스트한다(`AppContainerDiagnosticSinkTests`).
    static func makeDiagnosticSink(
        firebaseDecision: FirebaseBootstrap.Decision,
        logger: Logger
    ) -> any DiagnosticEventSink & BreadcrumbRecording {
        switch firebaseDecision {
        case .configure:
            return CrashlyticsDiagnosticSink()
        case .configureMessagingOnly:
            logger.notice("Firebase 는 Messaging 만 씁니다(Debug 빌드). 진단은 로그로만 남깁니다.")
        case .skipTests:
            logger.notice("Firebase 초기화 건너뜀(테스트 실행 중). 진단은 로그로만 남깁니다.")
        case .skipMissingConfigFile:
            logger.notice("Firebase 초기화 건너뜀(설정 파일 없음). 진단은 로그로만 남깁니다.")
        }
        return LoggerDiagnosticSink(logger: logger)
    }

    /// Firebase 를 모두 켰으면(Release) Analytics 로, 아니면 로그로만 남긴다.
    ///
    /// 건너뛴 이유는 `makeDiagnosticSink` 가 이미 남기므로 여기서는 남기지 않는다(`AppContainerEventTrackerTests`).
    static func makeEventTracker(firebaseDecision: FirebaseBootstrap.Decision, logger: Logger) -> any EventTracking {
        switch firebaseDecision {
        case .configure:
            FirebaseEventTracker()
        case .configureMessagingOnly, .skipTests, .skipMissingConfigFile:
            LoggerEventTracker(logger: logger)
        }
    }
}

private enum LogCategory {
    static let diagnostics = "Diagnostics"
    static let tracking = "Tracking"
}
