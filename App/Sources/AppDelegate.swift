//
//  AppDelegate.swift
//  AllEnds
//

import FirebaseCore
import FirebaseMessaging
import UIKit
import UserNotifications

/// 앱 전체 라우터의 소유자이자 알림 탭 처리 지점.
///
/// 콜드 스타트의 푸시 콜백은 뷰 트리보다 먼저 올 수 있다. AppDelegate 는
/// `didFinishLaunching` 전에 생성되므로 라우터를 여기서 만들어 뷰에 넘긴다.
@MainActor
final class AppDelegate: NSObject, UIApplicationDelegate {
    let router = AppRouter(gate: AllowAllDeepLinkGate())

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // 반환 전에 설정해야 콜드 스타트에서 탭한 알림도 didReceive 로 온다.
        UNUserNotificationCenter.current().delegate = self
        // 긴급 푸시용 APNs 토큰. Firebase 를 초기화하지 않았으면(테스트·설정 파일 없음) 넘길 곳이 없어 받지 않는다.
        // Firebase 는 AppContainer 가 이보다 먼저 초기화한다.
        if Self.isMessagingAvailable {
            application.registerForRemoteNotifications()
        }
        return true
    }

    /// swizzling 을 껐으므로(`FirebaseAppDelegateProxyEnabled = NO`) APNs 토큰을 직접 넘긴다.
    /// 그 뒤 긴급 토픽을 구독할 수 있으므로 `EmergencyTopicSubscriber` 에 알린다.
    func application(_: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        guard Self.isMessagingAvailable else { return }
        Messaging.messaging().apnsToken = deviceToken
        NotificationCenter.default.post(name: EmergencyTopicSubscriber.apnsTokenDidRegister, object: nil)
    }

    /// 실패하면 긴급 푸시만 오지 않는다. 다음 실행에서 다시 등록한다.
    /// 실기기에서는 entitlement·APNs 키 설정이 빠진 경우라 `EmergencyTopicSubscriber` 가 보고하게 알린다.
    /// 시뮬레이터는 환경에 따라 원격 푸시를 지원하지 않아 실패가 흔하므로 보고하지 않는다.
    func application(_: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        #if !targetEnvironment(simulator)
            NotificationCenter.default.post(
                name: EmergencyTopicSubscriber.apnsRegistrationDidFail,
                object: nil,
                userInfo: [EmergencyTopicSubscriber.apnsErrorCodeKey: (error as NSError).code]
            )
        #endif
    }

    private static var isMessagingAvailable: Bool {
        FirebaseApp.app() != nil
    }
}

/// 메인 액터에 격리된 적합성(SE-0470). 시스템이 콜백을 메인 액터에서 부르게 되어
/// 완료 처리가 메인 밖에서 불려 크래시하는 문제를 피한다.
extension AppDelegate: @MainActor UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard let url = PushPayload.destination(from: response.notification.request.content.userInfo) else { return }
        router.handle(url)
    }

    /// 앱을 쓰는 중에도 배너를 보여야 탭해서 이동할 수 있다.
    func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent _: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
