//
//  EmergencyTopicSubscriberTests.swift
//  AllEndsTests
//

@testable import AllEnds
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import PersistenceTesting
import Testing

@MainActor
@Suite("EmergencyTopicSubscriber")
struct EmergencyTopicSubscriberTests {
    private let store = InMemoryKeyValueStore()
    private let language = StubAppLanguageRepository(language: .korean)
    private let reporter = SpyDiagnosticReporter()
    private let messaging = FakeTopicMessaging()

    /// - Parameter yielding: 구독·해지 중에 다른 작업에 차례를 넘긴다. 겹친 호출이 끼어들 틈을 만든다.
    private func makeSubscriber(yielding: Bool = false) -> EmergencyTopicSubscriber {
        let messaging = messaging
        return EmergencyTopicSubscriber(
            store: store,
            languageRepository: language,
            reporter: reporter,
            isReady: { messaging.isReady },
            subscribe: { topic in
                if yielding {
                    await Task.yield()
                }
                try messaging.perform(.subscribe(topic))
            },
            unsubscribe: { topic in
                if yielding {
                    await Task.yield()
                }
                try messaging.perform(.unsubscribe(topic))
            }
        )
    }

    @Test("토픽 이름은 서버와 같이 emergency_ 뒤에 언어 원시값을 붙인다", arguments: [
        (AppLanguage.korean, "emergency_ko"),
        (.simplifiedChinese, "emergency_zh-Hans"),
        (.traditionalChinese, "emergency_zh-Hant"),
    ])
    func topic_matchesServer(language: AppLanguage, expected: String) {
        #expect(EmergencyTopicSubscriber.topic(for: language) == expected)
    }

    @Test("구독할 수 있으면 앱 언어의 토픽을 구독한다")
    func sync_ready_subscribesLanguageTopic() async {
        await makeSubscriber().sync()

        #expect(messaging.calls == [.subscribe("emergency_ko")])
    }

    @Test("APNs 토큰 전에는 구독하지 않는다")
    func sync_notReady_doesNothing() async {
        messaging.isReady = false

        await makeSubscriber().sync()

        #expect(messaging.calls.isEmpty)
    }

    @Test("이미 같은 토픽을 구독했으면 다시 부르지 않는다")
    func sync_sameTopic_noCall() async {
        await makeSubscriber().sync()

        await makeSubscriber().sync()

        #expect(messaging.calls.count == 1)
    }

    @Test("언어가 바뀌면 이전 토픽을 해지한 뒤 새 토픽을 구독한다")
    func sync_languageChanged_unsubscribesThenSubscribes() async {
        let subscriber = makeSubscriber()
        await subscriber.sync()
        language.setLanguage(.french)

        await subscriber.sync()

        #expect(messaging.calls == [
            .subscribe("emergency_ko"),
            .unsubscribe("emergency_ko"),
            .subscribe("emergency_fr"),
        ])
    }

    @Test("해지에 실패하면 보고하고 새 토픽은 구독하지 않는다")
    func sync_unsubscribeFails_reportsAndStops() async {
        let subscriber = makeSubscriber()
        await subscriber.sync()
        language.setLanguage(.french)
        messaging.failing = true

        await subscriber.sync()

        #expect(reporter.reported.map(\.errorType) == ["EmergencyTopicError.unsubscribeFailed"])
        #expect(!messaging.calls.contains(.subscribe("emergency_fr")))
    }

    @Test("구독에 실패하면 보고하고 다음에 다시 구독한다")
    func sync_subscribeFails_retriesNextTime() async {
        let subscriber = makeSubscriber()
        messaging.failing = true
        await subscriber.sync()
        messaging.failing = false

        await subscriber.sync()

        #expect(reporter.reported.map(\.errorType) == ["EmergencyTopicError.subscribeFailed"])
        #expect(messaging.calls == [.subscribe("emergency_ko"), .subscribe("emergency_ko")])
    }

    @Test("APNs 토큰 등록 알림을 받으면 구독한다")
    func apnsTokenNotification_subscribes() async {
        let center = NotificationCenter()
        let subscriber = makeSubscriber()
        subscriber.observeAPNsTokenRegistration(in: center)

        center.post(name: EmergencyTopicSubscriber.apnsTokenDidRegister, object: nil)
        await messaging.waitForCalls(1)

        #expect(messaging.calls == [.subscribe("emergency_ko")])
    }

    @Test("저장된 토픽이 같아도 이번 실행의 새 토큰이면 해지 없이 다시 구독한다")
    func registrationTokenReceived_newToken_resubscribes() async {
        await makeSubscriber().sync()

        // 백업에서 복원한 새 기기: 저장값은 그대로이고 토큰은 새것이다.
        await makeSubscriber().registrationTokenReceived("restored-device-token")

        #expect(messaging.calls == [.subscribe("emergency_ko"), .subscribe("emergency_ko")])
    }

    @Test("새 토큰을 받았을 때 저장된 토픽이 지금 언어와 다르면 먼저 해지한다")
    func registrationTokenReceived_newTokenWithStaleTopic_unsubscribesFirst() async {
        // 지난 실행: ko 를 구독한 뒤 fr 로 바꿨지만 해지에 실패해 저장값이 ko 로 남았다.
        await makeSubscriber().sync()
        language.setLanguage(.french)

        await makeSubscriber().registrationTokenReceived("same-token")

        #expect(messaging.calls.dropFirst() == [.unsubscribe("emergency_ko"), .subscribe("emergency_fr")])
    }

    @Test("같은 토큰을 다시 받으면 다시 구독하지 않는다")
    func registrationTokenReceived_sameToken_subscribesOnce() async {
        let subscriber = makeSubscriber()

        await subscriber.registrationTokenReceived("token")
        await subscriber.registrationTokenReceived("token")

        #expect(messaging.calls == [.subscribe("emergency_ko")])
    }

    @Test("겹쳐 불러도 차례로 실행해 해지와 구독을 한 번씩만 부른다")
    func sync_concurrent_serialized() async {
        let subscriber = makeSubscriber(yielding: true)
        await subscriber.sync()
        language.setLanguage(.french)

        async let first: Void = subscriber.sync()
        async let second: Void = subscriber.sync()
        _ = await (first, second)

        #expect(messaging.calls == [
            .subscribe("emergency_ko"),
            .unsubscribe("emergency_ko"),
            .subscribe("emergency_fr"),
        ])
    }

    @Test("APNs 등록 실패 알림을 받으면 오류 코드와 함께 보고한다")
    func apnsRegistrationFailed_reports() {
        let center = NotificationCenter()
        let subscriber = makeSubscriber()
        subscriber.observeAPNsTokenRegistration(in: center)

        center.post(
            name: EmergencyTopicSubscriber.apnsRegistrationDidFail,
            object: nil,
            userInfo: [EmergencyTopicSubscriber.apnsErrorCodeKey: 3000]
        )

        #expect(reporter.reported.map(\.errorType) == ["EmergencyTopicError.apnsRegistrationFailed"])
        #expect(reporter.reported.first?.errorCode == 3000)
    }

    @Test("빈 등록 토큰은 무시한다")
    func registrationTokenReceived_empty_ignored() async {
        await makeSubscriber().registrationTokenReceived("")

        #expect(messaging.calls.isEmpty)
    }
}

/// 구독·해지 호출을 순서대로 남기는 가짜 Messaging.
@MainActor
private final class FakeTopicMessaging {
    enum Call: Equatable {
        case subscribe(String)
        case unsubscribe(String)
    }

    struct Failure: Error {}

    var isReady = true
    var failing = false
    private(set) var calls: [Call] = []
    private var waiters: [(count: Int, continuation: CheckedContinuation<Void, Never>)] = []

    func perform(_ call: Call) throws {
        calls.append(call)
        let ready = waiters.filter { $0.count <= calls.count }
        waiters.removeAll { $0.count <= calls.count }
        ready.forEach { $0.continuation.resume() }
        if failing {
            throw Failure()
        }
    }

    /// 호출이 `count` 번 쌓일 때까지 기다린다.
    func waitForCalls(_ count: Int) async {
        guard calls.count < count else { return }
        await withCheckedContinuation { waiters.append((count, $0)) }
    }
}
