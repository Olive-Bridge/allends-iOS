//
//  AppContainer.swift
//  AllEnds
//

import Data
import DesignSystem
import Diagnostics
import Domain
import FeatureFlags
import FirebaseMessaging
import Foundation
import Networking
import os
import Persistence
import Settings
import Tracking

/// 앱의 조립 지점(composition root).
///
/// 구현 타입(`APIClientFactory`, Data 의 `Remote…Repository`·`Local…Repository`·`DailyContentPreparer`,
/// Persistence 의 `UserDefaultsKeyValueStore`·`FileSnapshotStore`,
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
    /// 앱 언어의 단일 출처. 서버 요청의 `lang` 과 저장본 키가 이 값을 쓴다.
    let appLanguageRepository: any AppLanguageRepository
    let todayRepository: any TodayRepository
    let countryRepository: any CountryRepository
    let worldRepository: any WorldRepository
    /// 기기에만 남기는 기도 기록. 오늘 탭·국가 상세·나의 기도가 함께 쓴다.
    /// 기도를 남기면 그날 남은 기도 알림을 지우도록 다시 예약한다.
    private(set) lazy var prayerRecordRepository: any PrayerRecordRepository = Self.reschedulingOnRecord(
        base: LocalPrayerRecordRepository(store: settingsStore, reporter: diagnosticReporter),
        reminders: { [weak self] in self?.reminderCoordinator }
    )
    /// 기도 알림 설정(켜기·시각).
    private(set) lazy var reminderSettingsRepository: any ReminderSettingsRepository = LocalReminderSettingsRepository(
        store: settingsStore,
        reporter: diagnosticReporter
    )
    /// 기도 알림 예약을 설정·기도 기록과 맞춘다. 앱 루트가 나타날 때·활성화·자정에 부른다.
    private(set) lazy var reminderCoordinator = ReminderCoordinator(
        settingsRepository: reminderSettingsRepository,
        scheduler: UserNotificationReminderScheduler(),
        prayerRecords: prayerRecordRepository,
        dateProvider: dateProvider,
        reporter: diagnosticReporter,
        // `SystemCurrentDateProvider` 와 같은 기준(그레고리력 + 지금 기기 시간대)으로 시각을 해석한다.
        calendar: {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = .current
            return calendar
        },
        isEnabled: !isRunningTests
    )
    /// 세계 탭에서 고정한 나라. 세계 탭과 국가 상세가 함께 쓴다.
    private(set) lazy var pinnedCountryRepository: any PinnedCountryRepository = LocalPinnedCountryRepository(
        store: settingsStore,
        reporter: diagnosticReporter
    )
    /// 오류 신고(`POST /v1/reports`). 앱·기기 정보와 앱 언어를 붙이고, 마지막 전송 시각을 기기에 남긴다.
    private(set) lazy var reportRepository: any ReportRepository = RemoteReportRepository(
        client: apiClient,
        settings: settingsStore,
        device: Self.makeReportDevice(),
        languages: appLanguageRepository,
        now: { Date() },
        reporter: diagnosticReporter
    )
    /// 신고 화면이 보냈다고 남기면 설정 화면이 토스트를 띄운다. 두 화면이 같은 값을 받는다.
    let reportSentNotice = ReportSentNotice()
    /// 기기 현지의 오늘 날짜.
    let dateProvider: any CurrentDateProviding = SystemCurrentDateProvider()
    /// 업데이트 정책과 공지(`GET /v1/config`).
    let configRepository: any ConfigRepository
    /// 오늘·내일 하루치를 미리 받고 오래된 저장본을 지운다.
    let dailyContentPreparer: any DailyContentPreparing
    /// 앱이 활성화될 때 설정 받기와 하루치 준비를 실행한다. 앱 루트가 scenePhase 를 넘긴다.
    private(set) lazy var activationRefresher = AppActivationRefresher(
        configRepository: configRepository,
        preparer: dailyContentPreparer,
        languageRepository: appLanguageRepository,
        isEnabled: !isRunningTests,
        deliverConfig: { [weak self] in self?.gateViewModel.update(config: $0) }
    )
    /// 강제·권장 업데이트와 공지로 앱 전체를 덮을지 정한다. 활성화 때 받은 설정을 `activationRefresher` 가 넘긴다.
    private(set) lazy var gateViewModel = AppGateViewModel(
        configRepository: configRepository,
        store: settingsStore,
        reporter: diagnosticReporter,
        appVersion: AppVersion(string: Self.appVersion)
    )
    /// 앱 언어의 긴급 지정 토픽을 구독한다. Firebase 를 초기화하지 않았으면 `connectMessaging` 이 연결하지 않고,
    /// APNs 토큰도 넘기지 않으므로(AppDelegate) 구독 시점이 오지 않는다.
    private(set) lazy var emergencyTopicSubscriber = EmergencyTopicSubscriber(
        store: settingsStore,
        languageRepository: appLanguageRepository,
        reporter: diagnosticReporter,
        isReady: { Messaging.messaging().apnsToken != nil },
        subscribe: { try await Messaging.messaging().subscribe(toTopic: $0) },
        unsubscribe: { try await Messaging.messaging().unsubscribe(fromTopic: $0) },
        logger: Self.makeTokenLogger()
    )
    /// 화면 모드와 앱 언어. 앱 루트가 이 값으로 다시 그리고, 피처는 `AppPreferencesControlling` 으로 받는다.
    private(set) lazy var preferences = AppPreferences(
        store: settingsStore,
        languageRepository: appLanguageRepository,
        reporter: diagnosticReporter,
        applyLanguage: { language in
            AppLocalization.setLanguageCode(language.rawValue)
        },
        writeSystemLanguage: { language in
            UserDefaults.standard.set([language.rawValue], forKey: SystemDefaultsKey.appleLanguages)
        },
        onLanguageChange: { [weak self] language in
            self?.languageDidChange(to: language)
        }
    )

    /// Firebase 를 어디까지 켰는지. 진단·이벤트 싱크와 Messaging 연결을 이 값으로 고른다.
    private let firebaseDecision: FirebaseBootstrap.Decision
    /// 테스트 호스트로 실행 중인지. 활성화 때 실제 서버를 부르지 않는다.
    private var isRunningTests: Bool {
        firebaseDecision == .skipTests
    }

    /// 앱 수명 동안 하나만 둔다. 설정(타임아웃 등)은 `APIClientFactory.makeSession()` 이 정한다.
    private let session: URLSession
    /// 기기 키-값 저장소(UserDefaults). 사용자 설정과 기기 기록을 둔다.
    private let settingsStore: any KeyValueStore = UserDefaultsKeyValueStore()

    init(configuration: AppConfiguration) {
        // 이 컨테이너는 didFinishLaunching 보다 먼저 만들어진다. 싱크를 고르기 전에 초기화해야 한다.
        firebaseDecision = FirebaseBootstrap.configureIfAvailable()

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
        // 원격 설정은 Firebase Remote Config 가 아니라 자체 서버의 `GET /v1/config` 를 쓴다(업데이트 정책·공지, `configRepository`).
        // 그 응답에는 기능 플래그가 없으므로 플래그는 코드에 선언한 기본값만 쓴다.
        featureFlags = DefaultFeatureFlagProvider()
        session = APIClientFactory.makeSession()
        apiClient = APIClientFactory.make(
            baseURL: configuration.apiBaseURL,
            session: session,
            logSubsystem: bundleIdentifier,
            activityObserver: NetworkBreadcrumbAdapter(recorder: diagnosticSink)
        )

        let settings = settingsStore
        let store = FileSnapshotStore(directory: Self.snapshotDirectory())
        let dates = dateProvider
        let client = apiClient
        let reporter = diagnosticReporter
        appLanguageRepository = Self.makeAppLanguageRepository(store: settings, reporter: reporter)
        todayRepository = RemoteTodayRepository(client: client, store: store, dateProvider: dates, reporter: reporter)
        countryRepository = RemoteCountryRepository(
            client: client,
            store: store,
            dateProvider: dates,
            reporter: reporter
        )
        worldRepository = RemoteWorldRepository(client: client, store: store, dateProvider: dates, reporter: reporter)
        configRepository = RemoteConfigRepository(
            client: client,
            settings: settings,
            store: store,
            dateProvider: dates,
            reporter: reporter
        )
        dailyContentPreparer = DailyContentPreparer(
            todayRepository: todayRepository,
            countryRepository: countryRepository,
            store: store,
            dateProvider: dates,
            reporter: reporter
        )
        connectMessaging()
    }

    /// 토큰 콜백과 APNs 토큰 등록 알림을 놓치지 않게 시작할 때 연결한다. APNs 토큰은 AppDelegate 가 넘긴다(swizzling 을 껐다).
    /// Firebase 를 초기화하지 않았으면 `Messaging.messaging()` 을 부를 수 없어 연결하지 않는다.
    private func connectMessaging() {
        switch firebaseDecision {
        case .configure, .configureMessagingOnly:
            Messaging.messaging().delegate = emergencyTopicSubscriber
            emergencyTopicSubscriber.observeAPNsTokenRegistration()
        case .skipTests, .skipMissingConfigFile:
            return
        }
    }

    /// 앱 언어를 바꾼 뒤 그 언어의 설정과 하루치를 받고(하루치는 진행 중인 준비가 있으면 거기에 합류한다),
    /// 긴급 토픽을 새 언어로 바꾼다.
    private func languageDidChange(to _: AppLanguage) {
        activationRefresher.refreshNow()
        let subscriber = emergencyTopicSubscriber
        Task { await subscriber.sync() }
        // 예약해 둔 기도 알림의 문구를 새 언어로 바꾼다.
        let reminders = reminderCoordinator
        Task { await reminders.reschedule() }
    }

    /// Debug 빌드에서만 FCM 토큰을 남긴다. 그 토큰으로 이 기기에만 시험 메시지를 보낸다
    /// (토픽으로 보내면 실제 사용자에게 간다).
    private static func makeTokenLogger() -> Logger? {
        #if DEBUG
            guard let bundleIdentifier = Bundle.main.bundleIdentifier else { return nil }
            return Logger(subsystem: bundleIdentifier, category: LogCategory.push)
        #else
            return nil
        #endif
    }

    /// 기도를 새로 남기면 기도 알림을 다시 예약하는 기도 기록. 연결이 빠지지 않았는지 테스트가 이 함수로 확인한다.
    ///
    /// 기록은 동기라 다시 예약은 기다리지 않고 메인 액터에서 시작한다.
    static func reschedulingOnRecord(
        base: any PrayerRecordRepository,
        reminders: @escaping @MainActor () -> ReminderCoordinator?
    ) -> ObservedPrayerRecordRepository {
        ObservedPrayerRecordRepository(base: base) { _ in
            Task { @MainActor in await reminders()?.reschedule() }
        }
    }

    /// 설치된 앱 버전(`CFBundleShortVersionString`). 읽지 못하면 빈 문자열.
    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: InfoKey.shortVersion) as? String ?? ""
    }

    /// 사용자가 고른 언어가 없으면 기기 선호 언어(`Locale.preferredLanguages`)로 정한다.
    private static func makeAppLanguageRepository(
        store: any KeyValueStore,
        reporter: any DiagnosticReporting
    ) -> any AppLanguageRepository {
        LocalAppLanguageRepository(store: store, preferredLanguages: { Locale.preferredLanguages }, reporter: reporter)
    }

    /// 응답 저장본 폴더. 시스템이 비울 수 있는 Caches 가 아니라 Application Support 아래에 둔다(백업 제외는 저장소가 켠다).
    private static func snapshotDirectory() -> URL {
        let directories = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        guard let support = directories.first else {
            preconditionFailure("Application Support 폴더가 없습니다.")
        }
        return support.appendingPathComponent(StoragePath.snapshots, isDirectory: true)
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
    static let push = "Push"
}

/// 시스템이 읽는 `UserDefaults.standard` 키.
private enum SystemDefaultsKey {
    /// 앱의 언어 목록. 다음 실행부터 `Bundle` 이 이 언어의 문구를 고른다.
    static let appleLanguages = "AppleLanguages"
}

private enum InfoKey {
    static let shortVersion = "CFBundleShortVersionString"
}

private enum StoragePath {
    /// Application Support 아래 저장본 폴더. 바꾸면 옛 폴더가 기기에 남으므로 지우는 코드를 함께 넣는다.
    static let snapshots = "Snapshots"
}
