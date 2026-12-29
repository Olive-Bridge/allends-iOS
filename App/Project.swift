//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

/// 앱은 조립만 한다. (App/Sources/DI: 의존성, App/Sources/Navigation: 탭·Route → 화면)
/// 피처는 구현과 Interface 를 모두 연결한다. 구현은 루트 화면을, Interface 는 Route 를 제공한다.
let project = Project.app(
    name: AppConstants.appName,
    dependencies: [
        .module(.feature("Today")),
        .module(.featureInterface("Today")),
        .module(.feature("World")),
        .module(.featureInterface("World")),
        .module(.feature("MyPrayer")),
        .module(.featureInterface("MyPrayer")),
        .module(.feature("Settings")),
        .module(.featureInterface("Settings")),
        .module(.data),
        .module(.domain),
        .module(.networking),
        .module(.core("Persistence")),
        .module(.designSystem),
        .module(.navigation),
        .module(.diagnostics),
        .module(.tracking),
        .module(.featureFlags),
        // Firebase 는 App 의 어댑터(App/Sources/Diagnostics, DI)만 쓴다. 모듈은 Firebase 를 모른다.
        // 원격 설정은 자체 서버(GET /v1/config)를 쓰므로 FirebaseRemoteConfig 는 넣지 않는다.
        .external(name: "FirebaseCrashlytics"),
        .external(name: "FirebaseCore"),
        // 긴급 지정 푸시(FCM 토픽 emergency_<lang>). 서버는 기기 토큰을 저장하지 않는다.
        .external(name: "FirebaseMessaging"),
    ],
    testDependencies: [
        // 테스트가 직접 import 하는 모듈. 앱을 거쳐 링크돼도 명시해야 `tuist inspect dependencies` 가 통과한다.
        .module(.designSystem), // 문구 번들 테스트의 AppLocalization
        .module(.diagnostics), // 진단 싱크·브레드크럼 테스트
        .testing(.diagnostics), // AppPreferences 테스트의 SpyDiagnosticReporter
        .module(.core("Persistence")), // AppPreferences 테스트의 KeyValueStore
        .testing(.core("Persistence")), // InMemoryKeyValueStore
        .module(.domain), // 활성화 실행기 테스트의 Repository 대역
        .testing(.domain), // StubAppLanguageRepository
        .module(.featureInterface("World")), // Route·라우터·딥링크 테스트의 WorldRoute
        .module(.featureInterface("MyPrayer")), // AppRoute 테스트의 MyPrayerRoute
        .module(.navigation), // AppRoute·라우터 테스트
        .module(.networking), // NetworkBreadcrumbAdapter 테스트
        .module(.tracking), // 이벤트 기록기 테스트
    ],
    targetSettings: [
        // Firebase 정적 라이브러리의 Objective-C 카테고리를 링크한다.
        "OTHER_LDFLAGS": "$(inherited) -ObjC",
        // dSYM 업로드 스크립트가 Tuist/.build/checkouts 의 SDK 스크립트를 읽는다.
        "ENABLE_USER_SCRIPT_SANDBOXING": "NO",
        // 배포 서명용 프로파일 이름. Scripts/app-store-ipa.sh 만 APP_STORE_PROFILE 을 넘긴다. 평소에는 비어 있어 자동 서명이다.
        // xcodebuild 인자로 PROVISIONING_PROFILE_SPECIFIER 를 바로 넘기면 프로파일을 쓸 수 없는 모듈 타깃까지 적용돼 실패한다.
        "PROVISIONING_PROFILE_SPECIFIER": "$(APP_STORE_PROFILE)",
    ],
    scripts: [
        // 빌드 설정(Debug/Release)에 맞는 GoogleService-Info.plist 를 앱에 넣는다(App/Firebase/README.md).
        .post(
            path: .relativeToRoot("Scripts/firebase-config.sh"),
            name: "Copy Firebase config",
            basedOnDependencyAnalysis: false
        ),
        // 언어별 홈 화면 이름(AppConstants.localizedAppNames)을 <언어>.lproj/InfoPlist.strings 로 넣는다.
        // 빌드 설정마다 이름이 달라(Debug 는 " Dev") 문구 카탈로그 대신 스크립트로 쓴다.
        .post(
            path: .relativeToRoot("Scripts/localized-display-names.sh"),
            name: "Localized display names",
            basedOnDependencyAnalysis: false
        ),
        // Release 이고 GoogleService-Info.plist 가 있을 때만 올린다. 아니면 경고만 남긴다.
        .post(
            path: .relativeToRoot("Scripts/crashlytics-upload-symbols.sh"),
            name: "Upload Crashlytics dSYM",
            inputFileListPaths: [
                .relativeToRoot("Tuist/.build/checkouts/firebase-ios-sdk/Crashlytics/CrashlyticsInputFiles.xcfilelist"),
            ],
            basedOnDependencyAnalysis: false
        ),
    ],
    additionalInfoPlist: [
        "CFBundleLocalizations": .array(AppConstants.supportedLanguages.map { .string($0) }),
        // HTTPS 외의 암호화를 쓰지 않는다. App Store Connect 의 수출 규정 질문을 업로드마다 건너뛴다.
        "ITSAppUsesNonExemptEncryption": false,
        // 실행 화면을 앱 바탕색(크림 / 다크 먹색)으로 칠해, 첫 화면으로 넘어갈 때 흰 화면이 번쩍이지 않게 한다.
        // 색 값은 Assets.xcassets 의 LaunchBackground(= ColorTokens.background)다.
        // 가운데에 앱 아이콘 그림(LaunchLogo)을 띄운다. 이미지 바탕이 LaunchBackground 와 같은 색이라 경계가 보이지 않는다.
        "UILaunchScreen": ["UIColorName": "LaunchBackground", "UIImageName": "LaunchLogo"],
        // FirebaseMessaging 의 AppDelegate swizzling 을 끈다. 메인 액터 async 알림 delegate(`AppDelegate`)와 겹치지 않게
        // APNs 토큰은 AppDelegate 가 직접 넘긴다.
        "FirebaseAppDelegateProxyEnabled": false,
    ],
    // 원격 푸시(APNs). 배포용으로 내보낼 때 Xcode 가 production 으로 바꿔 서명한다.
    // 개발자 계정에서 번들 ID 에 Push Notifications 와 Associated Domains 를 켜야 한다. 푸시를 실제로 받으려면 APNs 키를 Firebase 에 올린다.
    entitlements: .dictionary([
        "aps-environment": "development",
        // 나라 공유 주소를 앱에서 연다. 도메인의 /.well-known/apple-app-site-association 이 두 번들 ID 를 허용한다.
        "com.apple.developer.associated-domains": ["applinks:\(AppConstants.shareHost)"],
    ])
)
