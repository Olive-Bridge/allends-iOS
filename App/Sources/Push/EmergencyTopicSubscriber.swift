//
//  EmergencyTopicSubscriber.swift
//  AllEnds
//

import Data
import Diagnostics
import Domain
import FirebaseMessaging
import Foundation
import os
import Persistence

/// 앱 언어의 긴급 지정 토픽(`emergency_<lang>`) 하나만 구독한다.
///
/// 서버는 기기 토큰을 저장하지 않고 언어별 토픽으로 보낸다(`Server/app/services/push.py` 의 `topic_for`).
/// 구독은 FCM 등록 토큰이 있어야 되고, 토큰은 APNs 토큰을 넘긴 뒤에 생긴다. 그래서 APNs 토큰이 있을 때만(`isReady`) 맞춘다.
/// Firebase 문서는 토큰 콜백이 앱을 시작할 때마다 온다고 하지만, 오지 않아도 맞추도록 콜백만 기다리지 않는다.
/// 맞추는 시점은 APNs 토큰 등록(`apnsTokenDidRegister` 알림), 토큰 콜백, 앱 활성화, 언어 변경이다.
/// 언어가 바뀌면 이전 토픽을 먼저 해지한다.
///
/// 구독한 토픽은 기기에 남겨(`subscribedTopic`) 같은 토픽이면 다시 부르지 않는다. 다만 이 값은 기기 백업으로
/// 새 기기에 옮겨지고 FCM 토큰은 새로 만들어지므로, 이번 실행에서 처음 받은 토큰이거나 바뀐 토큰이면
/// 저장값을 믿지 않고 한 번 다시 구독한다(구독은 여러 번 불러도 같다). 저장된 토픽이 지금 언어와 다르면 그때도 먼저 해지한다
/// (같은 토큰으로 다시 시작했을 수 있고, 없는 토픽의 해지는 해가 없다).
/// 실패는 보고하고 다음 시점에 다시 맞춘다. 호출이 겹치면 차례로 실행한다.
@MainActor
final class EmergencyTopicSubscriber: NSObject {
    typealias TopicAction = @MainActor (String) async throws -> Void

    /// AppDelegate 가 APNs 토큰을 Messaging 에 넘긴 뒤 메인 스레드에서 보낸다.
    static let apnsTokenDidRegister = Notification.Name(NotificationName.apnsTokenDidRegister)
    /// AppDelegate 가 APNs 등록에 실패했을 때 메인 스레드에서 보낸다. `userInfo[apnsErrorCodeKey]` 에 오류 코드(`Int`).
    static let apnsRegistrationDidFail = Notification.Name(NotificationName.apnsRegistrationDidFail)
    static let apnsErrorCodeKey = NotificationName.errorCodeKey

    private let store: any KeyValueStore
    private let languageRepository: any AppLanguageRepository
    private let reporter: any DiagnosticReporting
    private let isReady: @MainActor () -> Bool
    private let subscribe: TopicAction
    private let unsubscribe: TopicAction
    private let logger: Logger?
    private var lastSync: Task<Void, Never>?
    private var apnsObservers: [any NSObjectProtocol] = []
    /// 이번 실행에서 확인한 FCM 등록 토큰.
    private var confirmedToken: String?
    /// 저장된 토픽을 믿지 않고 다시 구독해야 하는지. 새 토큰을 받으면 켜고, 구독에 성공하면 끈다.
    private var needsResubscribe = false

    /// - Parameters:
    ///   - isReady: 구독할 수 있는지. 앱은 `Messaging.messaging().apnsToken != nil` 을 넘긴다.
    ///   - subscribe: 토픽을 구독한다. 앱은 `Messaging.messaging().subscribe(toTopic:)` 를 넘긴다.
    ///   - unsubscribe: 토픽을 해지한다.
    ///   - logger: 있으면 받은 FCM 토큰을 남긴다(Debug 빌드, 시험 메시지용).
    init(
        store: any KeyValueStore,
        languageRepository: any AppLanguageRepository,
        reporter: any DiagnosticReporting,
        isReady: @escaping @MainActor () -> Bool,
        subscribe: @escaping TopicAction,
        unsubscribe: @escaping TopicAction,
        logger: Logger? = nil
    ) {
        self.store = store
        self.languageRepository = languageRepository
        self.reporter = reporter
        self.isReady = isReady
        self.subscribe = subscribe
        self.unsubscribe = unsubscribe
        self.logger = logger
    }

    /// 서버와 같은 토픽 이름. 언어 원시값(`zh-Hans` 등)을 그대로 붙인다. FCM 토픽 이름은 `[a-zA-Z0-9-_.~%]+` 다.
    static func topic(for language: AppLanguage) -> String {
        Topic.prefix + language.rawValue
    }

    /// APNs 토큰 등록·실패 알림을 받기 시작한다. 앱 시작 때 한 번 부른다(알림보다 먼저 등록해야 놓치지 않는다).
    ///
    /// 등록에 실패하면 긴급 푸시가 조용히 끊기므로(entitlement·APNs 키 설정 누락 등) 보고한다.
    func observeAPNsTokenRegistration(in center: NotificationCenter = .default) {
        guard apnsObservers.isEmpty else { return }
        // 두 알림 모두 `queue: .main` 이라 메인 스레드에서 온다.
        let registered = center.addObserver(
            forName: Self.apnsTokenDidRegister,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                Task { await self.sync() }
            }
        }
        let failed = center.addObserver(
            forName: Self.apnsRegistrationDidFail,
            object: nil,
            queue: .main
        ) { [weak self] note in
            let code = note.userInfo?[Self.apnsErrorCodeKey] as? Int
            MainActor.assumeIsolated {
                self?.report(.apnsRegistrationFailed, code: code)
            }
        }
        apnsObservers = [registered, failed]
    }

    /// FCM 등록 토큰을 받았다. 이번 실행에서 처음이거나 바뀐 토큰이면 다시 구독하고, 토픽을 맞춘다.
    func registrationTokenReceived(_ token: String?) async {
        guard let token, !token.isEmpty else { return }
        logger?.debug("FCM 등록 토큰: \(token, privacy: .public)")
        if token != confirmedToken {
            confirmedToken = token
            needsResubscribe = true
        }
        await sync()
    }

    /// 지금 앱 언어의 토픽으로 맞춘다. 구독할 수 없으면(APNs 토큰 전) 아무것도 하지 않는다. 앞선 호출이 끝난 뒤 실행한다.
    func sync() async {
        let previous = lastSync
        let task = Task {
            await previous?.value
            await self.performSync()
        }
        lastSync = task
        await task.value
    }

    private func performSync() async {
        guard isReady() else { return }
        let desired = Self.topic(for: languageRepository.currentLanguage())
        let subscribed = storedTopic()
        // 새 토큰이면 저장된 토픽이 같아도 다시 구독한다(그 토큰에는 구독이 없을 수 있다).
        guard needsResubscribe || subscribed != desired else { return }

        // 다른 토픽이 남아 있으면 먼저 해지한다. 새 토큰에 없는 토픽이어도 해지는 해가 없다.
        // (지난 실행에서 해지에 실패해 남은 토픽을 같은 토큰으로 다시 시작해도 여기서 정리된다.)
        if let subscribed, subscribed != desired {
            do {
                try await unsubscribe(subscribed)
            } catch {
                // 새 토픽까지 구독하면 두 언어로 받는다. 이전 토픽이 남은 채로 다음에 다시 해지부터 한다.
                report(.unsubscribeFailed, code: (error as NSError).code)
                return
            }
            storeTopic(nil)
        }
        do {
            try await subscribe(desired)
            storeTopic(desired)
            needsResubscribe = false
        } catch {
            report(.subscribeFailed, code: (error as NSError).code)
        }
    }

    private func storedTopic() -> String? {
        do {
            return try store.value(for: SettingKeys.subscribedTopic)
        } catch {
            // 해석하지 못하면 구독한 토픽을 모르는 것으로 본다. 새 토픽만 구독하고 덮어쓴다.
            reporter.reportPersistenceFailure(error)
            return nil
        }
    }

    private func storeTopic(_ topic: String?) {
        do {
            try store.setValue(topic, for: SettingKeys.subscribedTopic)
        } catch {
            // 문자열 인코딩은 실제로 실패하지 않는다. 키 타입이 바뀌어도 빠뜨리지 않게 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }

    private func report(_ failure: Failure, code: Int?) {
        reporter.report(DiagnosticFailure(
            operationID: nil,
            errorType: "\(Failure.typeName).\(failure.rawValue)",
            errorCode: code,
            summary: failure.rawValue,
            requestID: nil
        ))
    }

    /// 보고할 실패. 기기 안 실패라 operation ID 와 request ID 는 없다.
    private enum Failure: String {
        static let typeName = "EmergencyTopicError"

        case subscribeFailed
        case unsubscribeFailed
        case apnsRegistrationFailed
    }
}

/// Messaging 은 이 콜백을 메인 스레드에서 부른다(`FIRMessaging.m` 의 `notifyDelegateOfFCMTokenAvailability`).
/// 설치 ID 모드(`FirebaseMessagingInstallationIDEnabled`)를 켜지 않았으므로 토큰 콜백만 온다.
extension EmergencyTopicSubscriber: @MainActor MessagingDelegate {
    func messaging(_: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        Task { await registrationTokenReceived(fcmToken) }
    }
}

private enum Topic {
    static let prefix = "emergency_"
}

private enum NotificationName {
    static let apnsTokenDidRegister = "AllEnds.apnsTokenDidRegister"
    static let apnsRegistrationDidFail = "AllEnds.apnsRegistrationDidFail"
    static let errorCodeKey = "errorCode"
}

private enum SettingKeys {
    static let subscribedTopic = SettingKey<String?>(name: "subscribedTopic", defaultValue: nil)
}
