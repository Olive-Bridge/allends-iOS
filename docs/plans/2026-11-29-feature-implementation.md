# 기능 구현 (화면과 데이터 연결)

## 목표

샘플을 넣어 두었던 네 탭이 실제 데이터와 기기 기록으로 동작한다. 아래가 시뮬레이터에서 확인되면 끝이다.

- 오늘 탭은 저장해 둔 오늘의 나라를 바로 보여 주고, 뒤에서 서버에 다시 물어 다르면 바꾼다. 자정이 지나거나 앱으로 돌아오면 다음 나라로 바뀐다.
- 기도 버튼을 누르면 그 나라·그 날짜로 기록된다. 그날 자정까지 "기도했어요"로 남고, 앱을 다시 켜도 유지된다. 나의 기도 탭의 연속 기록·기도한 날·총 횟수·기도한 나라가 바로 반영된다.
- 세계 탭은 서버의 세계 현황과 197개국 목록을 보여 준다. 핀 고정과 순서는 앱을 다시 켜도 유지되고, 국가 상세의 핀과도 같은 값이다.
- 기도 알림은 처음부터 켜져 있다(기본 시간 3개). 정한 시각에 로컬 알림이 오고, 그날 기도하면 남은 알림은 오지 않는다. 권한을 거부했으면 iOS 설정으로 안내한다.
- 긴급 지정 푸시: 앱 언어의 `emergency_<lang>` 토픽을 구독한다. 알림을 누르면 그 나라의 상세가 열린다.
- 설정: 화면 모드가 앱 전체에 바로 적용된다. 앱 언어를 고르면 저장되고, 서버 데이터·국가명·초성 색인·토픽은 바로, 화면 문구는 다음 실행부터 그 언어를 따른다. 앱 버전 줄은 서버 정책으로 업데이트 / 최신 버전 / 현재 버전만 셋 중 하나를 보여 준다.
- 강제 업데이트, 권장 업데이트, 공지가 앱 전체를 덮는다. 닫을 수 없는 공지와 강제 업데이트는 앱을 막는다.
- 오류 신고: 설정에서 신고 화면을 열어 글을 쓰면 서버(`POST /v1/reports`)로 보낸다. 입력 제약과 보내는 횟수 제한이 있다. 관리자 페이지에서 신고 목록을 본다.
- Release 빌드에 샘플 데이터가 들어가지 않는다.

## 범위 밖

- 화면 문구 번역(xcstrings 의 6개 언어 채우기). 지금은 모든 xcstrings 에 원문(한국어)만 있다. "다국어 검토" 단계에서 한다.
- 서버 푸시(APNs)로 나라 이름을 넣은 기도 알림
- `docs/deferred-fixes.md` 가운데 이 작업과 관계없는 항목: `accentSubtle`·비활성 버튼 색, 검색 필드 모양, 수 표기 쉼표, 라틴 색인 넘침, 강조 바탕 위 작은 글자 색, Joshua Project 표기 이중화, 핀·삭제 아이콘의 `AppIcon` 이동
- 백그라운드 갱신(BGTaskScheduler)
- 첫 안내 화면(만들지 않기로 함)

## 전제

구현 세션은 이 문서만 읽는다. 조사에서 알아낸 사실 중 구현에 필요한 것을 옮겨 둔다.

### 기준

- iOS 17.0, Swift 6.0 언어 모드, Xcode 27. 최소 버전의 출처는 `Tuist/ProjectDescriptionHelpers/AppConstants.swift`
- 외부 의존성은 swift-openapi-runtime/urlsession, swift-http-types, firebase-ios-sdk 12.19.2 뿐이다. **새 의존성은 넣지 않는다.**
- 코딩 규약은 `.claude/rules/swift.md`·`tests.md`. 하드코딩 금지(문구는 `String(localized:bundle:)`, 수치는 파일 아래 `private enum Layout`, 상수는 `enum`), `!`·`try!` 금지, 새 싱글턴 금지, `@unchecked Sendable` 금지, 도메인별 `Error`
- **기획서(`../Docs/기획서.md`)와 코드가 다르면 코드가 우선이다.** 이 문서의 결정이 둘보다 우선이다.

### 저장소 현황

- **조립 지점:** `App/Sources/DI/AppContainer.swift:19-118`. Repository(`todayRepository`·`countryRepository`·`worldRepository`·`configRepository`·`appLanguageRepository`·`dailyContentPreparer`)가 이미 만들어져 있지만 화면은 쓰지 않는다. 구현 타입을 아는 곳은 여기뿐이다. 피처는 Domain 프로토콜만 받는다.
- **샘플을 넘기는 곳:** `AppContainer+Today.swift`(`TodayView(detail: .sample)`), `AppContainer+World.swift`(`WorldView(stats: .sample, countries: CountrySummary.samples, pinnedISO2s: …)`, `CountryDetail.sample(iso2:)`), `AppContainer+MyPrayer.swift`(`summary: .sample`, `PrayedCountry.samples`), `AppContainer+Settings.swift`(`SettingsSample.latestVersion = "1.1.0"`)
- **샘플 정의:** `Modules/Core/Domain/Sources/{CountryDetail,CountrySummary,PrayedCountry,PrayerSummary,WorldStats}+Sample.swift`, `SampleDate.swift`, `Modules/Features/MyPrayer/Sources/ReminderSection.swift` 의 `ReminderTimes`. 피처 데모 앱(`*/Demo/Sources/*DemoApp.swift`), `#Preview`, `ComponentSnapshotTests`, `PrayedCountrySortTests` 가 샘플에 기댄다.
- **화면 상태:** ViewModel 이 없다. 모두 `@State` 이고 저장하지 않는다.
  - `TodayView.swift:19` `isPrayed`
  - `CountryDetailView.swift:53-54` `isPrayed`, `isPinned`
  - `WorldView.swift:106-111` `query`, `filter`, `pinned`(순서 유지, `pin`/`unpin`/`movePinned` 구현됨), `isEditingPinned`
  - `ReminderSection.swift:261-262` `isOn = true`, `times = ReminderTimes.initial`(7:00, 12:30, 21:00), 최대 3개
  - `SettingsView.swift:529` `appearance`. 버전 비교는 문자열(`latestVersion != appVersion`, `:531`). 오류 신고와 업데이트 버튼의 액션은 `{}`
  - `LanguageSelectionView.swift:637` `selection = AppLanguage.current`. 저장하지 않는다.
- **언어:**
  - `Settings/Sources/AppLanguage+Display.swift:20` `AppLanguage.current` 는 `Locale.preferredLanguages` 를 쓰고 `AppLanguageRepository` 를 무시한다.
  - 국가명 `CountryDetail.displayName(iso2:)`(`CountryProfile/Sources/CountryDetail+Display.swift`)은 `Locale.current` 를 쓴다.
  - 세계 탭의 색인 `IndexKey.keys(for: .current)`(`WorldView.swift:113`)와 정렬 `localizedStandardCompare`(`CountrySection.swift:22`)도 현재 locale 을 따른다.
  - 앱 언어의 단일 출처는 `AppLanguageRepository`(구현 `Data/Sources/LocalAppLanguageRepository.swift`, 키 `selectedLanguage`)다.
- **기기 저장:** `Persistence` 에 `KeyValueStore`(UserDefaults, 동기), `SettingKey<Value: Codable & Sendable>`, `KeyValueStore.value(for:)`·`setValue(_:for:)`(`throws(PersistenceError)`), `SnapshotStore`(파일, async, 백업 제외)가 있다. 테스트 대역은 `Persistence/Testing` 의 `InMemoryKeyValueStore`·`InMemorySnapshotStore`·`FailingSnapshotStore`. 실패 보고는 `reporter.reportPersistenceFailure(_:)`(Data)
- **읽기 규칙:** 저장본을 먼저(`cached…`, 서버에 가지 않음), 서버는 뒤에서(`refresh…`, `throws(XxxError)`) 받는다. 실패 보고는 Repository 가 한다. 화면은 받은 에러로 상태만 정한다.
- **날짜:** `CurrentDateProviding.today() -> LocalDate`(앱 구현 `SystemCurrentDateProvider`), `LocalDate`(Codable `yyyy-MM-dd`, `adding(days:)`, Comparable), 테스트 대역 `Domain/Testing` 의 `StubCurrentDateProvider`
- **설정:** `ConfigRepository.cachedConfig()`·`refreshConfig(language:)`·`visibleNotices(in:now:)`·`dismissNotice(id:)`. `UpdatePolicy.requirement(for: AppVersion) -> UpdateRequirement(.none/.recommended/.required)`. `AppVersion(string:)` 은 Comparable 이다. `Notice` 에는 `isDismissible`·`isActive(at:)` 가 있다.
- **활성화:** `App/Sources/DI/AppActivationRefresher.swift` 는 첫 active, 그리고 background 뒤 active 때 `refreshConfig`·`prepare` 를 부르고 결과를 버린다. 테스트(`AppActivationRefresherTests`)가 이 실행 시점을 고정한다.
- **푸시:**
  - `App/Sources/Push/PushPayload.swift` 는 `link` 키를 읽는다. 서버(`Server/app/services/push.py`)는 `{"type": "emergency", "iso2", "date"}` 를 보낸다.
  - `AppDelegate.swift` 는 `UNUserNotificationCenter.delegate` 만 설정한다. FirebaseMessaging 은 링크만 되어 있고 import·호출이 없으며, swizzling 이 켜져 있다.
  - entitlement 는 `aps-environment` 하나이고 `UIBackgroundModes` 는 없다(`App/Project.swift`).
  - Firebase 초기화는 `FirebaseBootstrap.configureIfAvailable()` 이 정한다: Debug 는 Messaging 만, 테스트 호스트는 건너뛴다.
- **내비게이션:**
  - `AppRouter.handle(_ url:)` 는 `DeepLinkParser` 를 거쳐 탭을 고르고 스택을 바꾼다. 딥링크 `allends://world/countries/KR`
  - `DeepLinkGate.canOpen(_:)` 의 지금 구현은 `AllowAllDeepLinkGate`
  - `WorldRoute(pathComponents:)` 는 나라 코드를 검증하지 않는다.
  - `Routing` 에는 `push`·`popToRoot`·`present(_:style:)`·`dismiss` 가 있다.
- **세계 탭 색인:** 이미 자체 구현이다(`IndexBar`·`IndexBarOverlay`·`IndexKey`, 한글 초성을 산술로 구한다). iOS 26 의 `sectionIndexLabel` 은 쓰지 않는다.
- **피처 의존:** 피처 4개의 `Project.swift` 의존은 countryProfile·designSystem·domain·navigation(+ MyPrayer 는 WorldInterface)이다. Persistence 는 넣지 않는다. 테스트 대역은 `.testing(...)` 으로 testDependencies 에 적는다(`Tuist/ProjectDescriptionHelpers/Project+Templates.swift:16-27`). Domain 의 대역 타깃 이름은 구현 중 확인한다(`Modules/Core/Domain/Testing`).
- **서체:** `AppFontProvider(serifScript:)` 는 있지만 테마가 항상 `SerifScript.korean` 이다(`Theme.standard`).
- **API 클라이언트:** 서버 코드에서 명세를 뽑는다(`Scripts/openapi-sync.sh` → `Scripts/openapi-generate.sh`). `/v1/admin`·`/v1/internal` 은 빠지고 operationId 는 짧은 이름(`getToday`)이 된다. 오류는 `{"error": {"code", "message"}}` default 응답이다. 서버 오류 코드 해석은 `Data/Sources/ServerErrorCode.swift`

### 서버 현황 (`../Server`, 비공개 저장소, main 직접 커밋은 훅이 막는다)

- FastAPI. 공개 라우터 `app/api/v1/public/*.py`, 관리자 `app/api/v1/admin/*.py`, 묶음 `app/api/v1/router.py`. 모델 `app/models`, 스키마 `app/schemas/{public,admin}.py`, 언어 enum `app/core/domain.py` 의 `Lang`
- 마이그레이션 `migrations/versions/0008_*` 까지. Alembic
- 로그인 실패 제한 패턴: `app/services/login_throttle.py`·`login_failures` 테이블. 정리 작업: `app/services/maintenance.py`(`POST /v1/internal/maintenance/cleanup`). 감사 로그: `app/services/audit.py`
- **Worker 가 공개 API 를 앞에서 막는다**(`worker/publicApiGuard.ts`):
  - GET·HEAD 가 아닌 메서드는 405, 모르는 경로는 404
  - 공개 경로를 더하면 `PUBLIC_ROUTES` 에도 더해야 한다
  - IP당 1분 300회 제한(`wrangler.jsonc` 의 `ratelimits`)
  - 검사는 `npm test`, `npm run typecheck`
- 관리자 웹 `/admin`(`app/admin_ui`). 서버 오류 코드는 한국어 문구로 바꿔 보여 준다.
- 운영 정보는 `Server/README.md`. 공개 경로·DB 테이블이 바뀌면 README 의 "공개 API 남용 막기"와 기획서 API·DB 표도 고친다.

### 쓰기로 한 API (모두 iOS 17 이하에서 도입, 폴백 불필요)

| API | 도입 | 용도 |
|---|---|---|
| `UNUserNotificationCenter.requestAuthorization(options:)`, `notificationSettings()`, `add(_:)`, `removePendingNotificationRequests(withIdentifiers:)`, `pendingNotificationRequests()` | iOS 10 (async 판은 iOS 15) | 로컬 알림. 삭제 API 시그니처는 조사에서 문서 본문을 못 받았다. 구현 중 SDK 헤더로 확인한다. |
| `UNCalendarNotificationTrigger(dateMatching:repeats: false)` | iOS 10 | 날짜를 박은 1회 알림 |
| `UIApplication.openNotificationSettingsURLString` | iOS 16 | 거부 시 이 앱의 알림 설정 열기 |
| `Messaging.messaging().subscribe(toTopic:)`·`unsubscribe(fromTopic:)`(async throws), `apnsToken`, `MessagingDelegate.messaging(_:didReceiveRegistrationToken:)` | Firebase 12 | 긴급 토픽. 토큰을 받은 뒤 구독한다. |
| `UIApplication.registerForRemoteNotifications()`, `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` | iOS 3 | swizzling 을 끈 뒤 APNs 토큰을 직접 넘긴다. |
| `View.preferredColorScheme(_:)` | iOS 13 | 화면 모드. 시트 안까지 안 먹으면 창의 `overrideUserInterfaceStyle` 로 바꾼다(구현 중 확인). |
| `EnvironmentValues.locale` | iOS 13 | 앱 언어 locale 을 화면에 내린다. |
| `String.compare(_:options:range:locale:)` | iOS 2 | 앱 언어 기준 사전순 정렬 |
| `NSCalendarDayChanged`(`Notification.Name.NSCalendarDayChanged`) | iOS 8 | 자정에 오늘의 나라 다시 읽기 |
| `AccessibilityNotification.Announcement` | iOS 17 | 기도 완료를 VoiceOver 로 알림 |
| `openURL` 환경 값 | iOS 14 | App Store 열기 |

### 알려진 함정

- **대기 알림 한도:** 앱당 64개. 공식 문서에는 없고 Apple 포럼에서 확인된 값이다. 시간 3개 × 14일 = 42개로 둔다.
- **FCM 토픽:** 토큰을 받기 전에 구독하면 실패한다. 언어를 바꾸면 이전 토픽을 반드시 해지한다. Firebase 콘솔에서 토픽으로 시험 메시지를 보내면 실제 사용자에게 간다. 개발 빌드 로그에 FCM 토큰을 남겨 기기 토큰으로 시험한다.
- **앱 언어와 문구:** `Bundle` 의 지역화는 실행 중에 바뀌지 않는다. `AppleLanguages` 에 쓰면 다음 실행부터 반영된다.
- **화면 모드와 시트:** `preferredColorScheme` 이 시트 안까지 적용되지 않는 경우가 있다.
- **저장본 정리 경합**(deferred R2-5): `SnapshotCleaner` 는 `savedOn` 을 읽고 지우는 두 단계라, 피처가 `refreshStats`·`refreshDetail` 을 부르기 시작하면 방금 쓴 저장본을 지울 수 있다.
- **iOS 시뮬레이터:** 원격 푸시 토큰과 메일은 시험하기 어렵다. 로컬 알림은 시뮬레이터에서 확인할 수 있다.

## 결정 사항

| 결정 | 선택 | 이유 |
|---|---|---|
| 화면 구조 | 피처마다 `@MainActor @Observable final class XxxViewModel`. 뷰는 `@State private var viewModel` 로 들고, 컨테이너가 Domain 프로토콜을 넣어 만든다. | 사용자 결정(MVVM). 기존 "피처는 Domain 프로토콜만" 규칙을 그대로 지킨다. |
| 기도 기록·핀·알림 설정 저장 | Domain 프로토콜 + Data 구현. 저장은 기존 `KeyValueStore`(UserDefaults) + `SettingKey`. 통계는 메모리에서 계산한다. | 사용자 결정. 기록은 나라·날짜 쌍이라 1년에 수백 건이다. 플랫폼 조사는 SwiftData 를 권했지만 이 규모에서는 새 저장 방식을 들일 이유가 없다. UserDefaults 는 기기 백업에 들어간다(iCloud 동기화와는 다르다). 파일 저장본(`SnapshotStore`)은 백업에서 빠지므로 쓰지 않는다. |
| 여러 탭 사이의 기록 반영 | 화면이 나타날 때(`.task`)와 자기 동작 뒤에 ViewModel 이 저장소를 다시 읽는다. 변경 알림 스트림은 두지 않는다. | 같은 기록을 오늘 탭·상세·나의 기도가 함께 쓰지만, 한 화면만 보이므로 나타날 때 읽으면 충분하다. |
| 기도 하루 1회와 자정 | 기록 키는 (iso2, 기기 현지 `LocalDate`). 같은 쌍은 다시 저장하지 않는다. 오늘 탭은 `NSCalendarDayChanged` 와 활성화 때 다시 읽는다. | 기획서 "나라마다 하루에 한 번, 자정까지 기도했어요". |
| 기도한 나라 수의 분모 | 저장된 나라 목록 수. 목록이 아직 없으면 Domain 상수 `CountryCatalog.totalCount = 197` | 기획서는 ÷197. 목록 수와 맞춘다. |
| 알림 기본값 | 켜짐, 기본 시간 3개(7:00, 12:30, 21:00, 지금 코드 값) | 사용자 결정. 시간은 코드 우선. 샘플이 아니라 Domain 의 기본값으로 옮긴다. |
| 알림 권한 요청 시점 | 첫 실행 뒤 첫 활성화 때 한 번(알림 설정이 켜져 있고 권한이 아직 정해지지 않았을 때) | 첫 안내 화면이 없고 기본값이 켜짐이라 다른 시점이 없다. 같은 권한이 긴급 푸시에도 쓰인다. |
| 알림 예약 방식 | 날짜를 박은 1회 알림을 오늘부터 14일 치 등록한다. 활성화·설정 변경·기도·날짜 변경 때 전부 지우고 다시 만든다. 오늘 기도했으면 오늘 남은 알림은 만들지 않는다. | 반복 알림으로는 "그날만 건너뛰기"를 할 수 없다. 42개 < 64개. 14일 넘게 앱을 열지 않으면 알림이 끊기는데, 이는 받아들인다. |
| 알림 문구 | "오늘의 나라를 위해 기도해요" 하나. 앱 문자열로 둔다. | 기획서. 예약 시점에 나라를 모른다. |
| 긴급 푸시 탭 | `{type: "emergency", iso2, date}` → `allends://world/countries/{ISO2}` 로 바꿔 기존 딥링크로 연다. `type` 이 다르거나 iso2 가 대문자 두 글자가 아니면 무시한다. | 기존 딥링크 경로를 그대로 쓴다. 상세에도 기도 버튼이 있다. |
| FCM swizzling | 끈다(`FirebaseAppDelegateProxyEnabled = NO`). APNs 토큰은 `AppDelegate` 가 넘긴다. | deferred-fixes. 메인 액터 async delegate 와 겹치지 않게 한다. |
| 앱 언어 | 앱 안에서 고른다. `AppLanguageRepository.setLanguage` 와 `UserDefaults.standard` 의 `AppleLanguages`([고른 언어])에 함께 쓰고, "앱을 다시 열면 화면 문구가 바뀌어요"라고 안내한다. 서버 요청 언어·국가명·정렬·색인·토픽·서체 테마는 바로 바뀐다. | 사용자 결정. 문구 번역은 아직 없다(범위 밖). |
| 앱 언어 locale 전달 | 루트에서 `.environment(\.locale, Locale(identifier: language.rawValue))`. 국가명·색인·정렬은 이 locale 을 인자로 받는다(`displayName(iso2:locale:)`). | 화면이 기기 locale 대신 앱 언어를 따르게 한다. |
| 화면 모드·언어를 앱 전체가 보기 | App 에 `@MainActor @Observable final class AppPreferences` 를 둔다. Domain 의 `@MainActor protocol AppPreferencesControlling`(appearance·language 읽기와 바꾸기)을 따른다. 저장은 `KeyValueStore`·`AppLanguageRepository`, 바꾸면 토픽·설정 다시 받기·하루치 준비를 부른다. | 루트가 바로 다시 그려야 하고, 피처는 Domain 프로토콜만 안다. `AppearanceMode` 는 Settings 에서 Domain 으로 옮긴다. |
| 앱 버전 줄 | `cachedConfig()?.update` 로 판정한다. 최신 버전보다 낮으면 "현재 · 최신" + 업데이트 버튼, 줄 전체를 누르면 `storeURL`. 같거나 높으면 "최신 버전". 설정이 없으면 현재 버전만. 비교는 `AppVersion` | 기획서. 최신 값의 출처는 코드대로 `/v1/config` 다(플랫폼 조사가 든 iTunes Lookup 과 Firebase Remote Config 는 쓰지 않는다). |
| 업데이트·공지 표시 | 앱 루트 위에 덮는 화면(`AppGateView`)을 둔다. 우선순위: 강제 업데이트 > 닫을 수 없는 공지(앱을 막는다) > 권장 업데이트(닫으면 그 최신 버전으로는 다시 띄우지 않는다) > 닫을 수 있는 공지(하나씩, 닫으면 `dismissNotice`). 덮는 화면이 뜨면 열린 모달을 닫는다. 막고 있는 동안 딥링크는 미뤘다가 풀린 뒤 연다. | 사용자 결정(앱 전체를 덮고, 닫을 수 없는 공지는 점검 안내처럼 앱을 막는다). |
| 설정 받기 결과 전달 | `AppActivationRefresher` 가 받은 `AppConfig` 를 `AppGateViewModel.update(config:)` 에 넘긴다. 게이트는 시작할 때 `cachedConfig()` 로 먼저 판정한다. | 오프라인에서도 강제 업데이트가 유지된다. 실행 시점 규칙(기존 테스트)은 그대로 둔다. |
| 오류 신고 | 메일이 아니라 앱 안의 작성 화면에서 `POST /v1/reports` 로 보낸다. 서버 엔드포인트도 이 작업에서 만든다(서버 저장소의 별도 PR). | 사용자 결정 |
| 오류 신고 내용 | 종류(앱 문제 / 잘못된 정보, 필수), 나라(잘못된 정보일 때만, 선택), 내용(앞뒤 공백 뺀 10~1000자, 남은 글자 수 표시). 자동으로 앱 버전·iOS 버전·기기 모델 식별자(`iPhone17,1` 형식)·앱 언어를 붙인다. 이메일 칸은 두지 않는다. | 사용자 결정(이메일 없음). 개인정보를 받지 않는다. |
| 오류 신고 제한 | 앱: 보내는 중에는 버튼을 막고, 보낸 뒤 60초 동안 다시 보낼 수 없다(마지막 전송 시각을 기기에 저장). Worker: `/v1/reports` 만 POST 를 받는다. JSON·본문 8KB 이하, IP당 60초 3회. 서버: 같은 IP(해시) 하루 10건, 전체 하루 500건을 넘으면 429 `RATE_LIMITED` | 공개 저장소에 주소가 드러나 있어 스팸을 막아야 한다. Cloudflare rate limit 의 기간은 10초나 60초만 된다. |
| 신고 개인정보 | IP 는 원문 대신 서버 비밀값으로 만든 HMAC 해시만 저장하고, 7일 뒤 정리 작업이 지운다. 신고는 처리(resolved)한 지 1년 지나면 지운다. | 횟수 제한에만 필요하다. |
| 기도 기록과 Analytics | 기도 이벤트에 나라를 넣지 않는다. 이번 작업에서는 이벤트를 새로 만들지 않는다. | 기획서 "Analytics 에 기도 기록을 보내지 않는다" |
| 저장본 정리 경합 | `SnapshotStore` 에 "저장 날짜가 기준보다 앞일 때만 지우기"를 저장소 격리 안에서 하는 메서드를 더하고, `SnapshotCleaner` 가 그것을 쓴다. | deferred R2-5. 정리를 먼저 하는 순서(D6)는 그대로 둔다. |
| 서체 테마 | 앱 언어가 zh-Hans/zh-Hant 면 그에 맞는 `SerifScript` 로 테마를 만든다. | deferred-fixes |
| PR 단위 | 문서 하나에 PR 6개: A 서버 오류 신고 → B 데이터 연결 → C 기도 기록·핀 → D 알림·푸시 → E 업데이트·공지 → F 오류 신고(iOS). A 는 서버 저장소, 나머지는 iOS. F 는 A 가 배포된 뒤에 한다. | 사용자 결정 |

## 변경 계획

각 단계는 독립적으로 빌드가 통과해야 하고, 커밋 하나 분량이다. 브랜치는 PR마다 따로 만든다(`main` 직접 커밋 금지).

### PR A — 서버: 오류 신고 API (`../Server`, 브랜치 `feat/reports`)

#### A1. 신고 테이블과 마이그레이션
- 파일: `app/models/report.py`(새 파일), `app/models/__init__.py`, `migrations/versions/0009_reports.py`
- 변경:
  - `reports` 테이블의 열:
    - id
    - category (text CHECK `app_problem`·`wrong_info`)
    - iso2 (FK `countries.iso2`, null 가능)
    - body (text)
    - app_version, os_version, device_model, lang (CHECK 7개)
    - ip_hash (text, null 가능)
    - status (CHECK `new`·`resolved`, 기본 `new`)
    - created_at, resolved_at
  - 인덱스: (ip_hash, created_at), (created_at), (status, id)
  - 규칙은 기존과 같다: text + CHECK, timestamptz
- 검증: `alembic upgrade head` 후 `downgrade -1` 이 둘 다 통과한다.

#### A2. `POST /v1/reports`
- 파일: `app/api/v1/public/reports.py`(새 파일), `app/api/v1/router.py`, `app/schemas/public.py`, `app/services/report_throttle.py`(새 파일), `app/core/config.py`(제한값·HMAC 비밀 이름), `app/core/errors.py`(필요하면 `RATE_LIMITED`)
- 변경:
  - 요청 `ReportIn{category, iso2?, body, app_version, os_version, device_model, lang}`. 응답은 201 `{id}`, `Cache-Control: no-store`
  - 검증:
    - body 는 앞뒤 공백을 빼고 10~1000자. 제어 문자는 줄바꿈만 허용
    - app_version 은 `^\d+\.\d+\.\d+$`, os_version 은 20자 이하 숫자·점
    - device_model 은 `^[A-Za-z0-9,]{1,40}$`, lang 은 `Lang`
    - iso2 가 있으면 대문자 두 글자이고 활성 나라여야 한다. category 가 `wrong_info` 가 아니면 iso2 는 null 이어야 한다.
    - 실패하면 422 `VALIDATION_FAILED`
  - 횟수: `CF-Connecting-IP` 의 HMAC 해시로 최근 24시간 10건, 전체 24시간 500건. 넘으면 429 `RATE_LIMITED` + `Retry-After`
- 검증: `tests/` 에 정상 저장·각 검증 실패·IP 제한·전체 제한 테스트(pytest)

#### A3. Worker 가 신고 POST 를 통과시킨다
- 파일: `worker/publicApiGuard.ts`, `worker/publicApiGuard.test.ts`, `worker/index.ts`, `wrangler.jsonc`
- 변경:
  - `/v1/reports` 는 POST 만 받는다. 쿼리가 있으면 422, `Content-Type: application/json` 이 아니면 415, 본문이 8KB를 넘으면 413
  - 신고 전용 rate limit 바인딩(IP당 60초 3회)을 두고, 캐시는 하지 않는다.
  - 다른 공개 경로의 GET 전용 규칙은 그대로 둔다.
- 검증: `npm test`, `npm run typecheck`

#### A4. 관리자 신고 목록과 정리
- 파일: `app/api/v1/admin/reports.py`(새 파일), `app/schemas/admin.py`, `app/services/maintenance.py`, `app/services/audit.py`(작업 종류), `app/admin_ui/…`(신고 탭)
- 변경:
  - `GET /v1/admin/reports?status=&before=&limit=`: 최신순, id 페이지
  - `PATCH /v1/admin/reports/{id}` 로 status 를 바꾸고 감사 로그를 남긴다.
  - 정리 작업: ip_hash 는 7일 뒤 null 로 바꾸고, resolved 1년 지난 신고는 지운다.
  - 관리자 페이지에 '오류 신고' 탭을 더한다: 목록, 내용 보기, 처리 표시, 나라·앱 버전 표시
- 검증: pytest(목록 필터·상태 변경·감사 로그·정리), 로컬 `/admin` 에서 눈으로 확인

#### A5. 문서
- 파일: `Server/README.md`("공개 API 남용 막기", 관리자 API, 비밀값 위치), `../Docs/기획서.md`(API 표에 `POST /v1/reports`·관리자 신고 API, DB 표에 `reports` 를 더해 17개, 설정 탭 '오류 신고'를 "앱 안 작성 화면 → 서버 전송"으로)
- 검증: 문서의 경로·테이블 이름이 코드와 같다.

### PR B — iOS: 데이터 연결 (오늘·세계·상세·설정)

#### B1. 저장본 정리 경합 고치기
- 파일: `Modules/Core/Persistence/Sources/SnapshotStore.swift`·`FileSnapshotStore.swift`·`Testing/Sources/InMemorySnapshotStore.swift`·`FailingSnapshotStore.swift`, `Modules/Core/Data/Sources/SnapshotCleaner.swift`
- 변경: `removeIfSaved(before: LocalDate, key:)` 처럼 읽기와 지우기를 저장소 격리 안에서 한 번에 하는 메서드를 더하고, 정리가 그것을 쓴다. 이름과 시그니처는 구현 중 정한다. `savedOn` 봉투 해석이 Persistence 쪽으로 가야 하면 날짜를 꺼내는 클로저를 받는다.
- 검증: 정리 중 같은 키에 새 저장이 끼어들면 새 저장본이 남는 테스트. 기존 `DailyContentPreparerTests` 통과
- deferred-fixes 의 "저장본 정리" 항목을 지운다.

#### B2. 앱 설정 도메인(화면 모드·언어)과 `AppPreferences`
- 파일:
  - `Domain/Sources/AppearanceMode.swift`(Settings 에서 옮김)
  - `Domain/Sources/AppPreferencesControlling.swift`
  - `Domain/Testing/Sources/StubAppPreferences.swift`
  - `App/Sources/DI/AppPreferences.swift`(새 파일)
  - `App/Sources/AllEndsApp.swift`
  - `App/Sources/DI/AppContainer.swift`
- 변경:
  - `AppPreferences` 의 상태는 appearance(`KeyValueStore`, 키 `appearanceMode`)와 language(`AppLanguageRepository`)
  - `setLanguage` 가 하는 일:
    - 저장소와 `AppleLanguages` 에 쓴다.
    - 설정 다시 받기와 하루치 준비를 부른다(`AppActivationRefresher` 에 "지금 실행" 진입점을 더한다).
    - 토픽 바꾸기 훅을 부른다. 지금은 빈 훅이고 D2 에서 채운다.
  - 루트에 다음을 적용한다:
    - `.preferredColorScheme`
    - `.environment(\.locale, …)`
    - 언어에 맞는 서체 테마(`Theme` 를 `AppFontProvider(serifScript:)` 로 만든다)
- 검증: `AppPreferences` 테스트(기본값 system, 바꾸면 저장, 언어를 바꾸면 갱신 진입점 호출). 앱 빌드 통과

#### B3. 국가명·정렬·색인이 앱 언어를 따른다
- 파일: `CountryProfile/Sources/CountryDetail+Display.swift`, 이를 부르는 곳(`WorldView`, `CountryListRow`, `PinnedCountriesSection`, `PrayedCountriesView`, `PrayButtonBar` 등은 grep 으로 찾는다), `World/Sources/CountrySection.swift`, `World/Sources/WorldView.swift`, `Settings/Sources/AppLanguage+Display.swift`
- 변경:
  - `displayName(iso2:locale:)` 로 바꾸고, 화면은 `@Environment(\.locale)` 을 넘긴다.
  - `CountrySection.make` 는 `compare(_:options:range:locale:)` 로 정렬한다.
  - `IndexKey.keys(for: locale)` 에는 환경 locale 을 넘긴다. 검색 비교도 같은 locale 을 쓴다.
  - `AppLanguage.current` 는 지운다.
- 검증: `CountrySectionTests`·`IndexKeyTests` 에 locale 인자 케이스를 더한다(ko 는 초성, en 은 A~Z, fr 은 악센트 정렬).

#### B4. 오늘 탭 ViewModel
- 파일: `Features/Today/Sources/TodayViewModel.swift`(새 파일), `TodayView.swift`, `Today/Project.swift`(testDependencies 에 Domain 대역), `Today/Tests/TodayViewModelTests.swift`, `App/Sources/DI/AppContainer+Today.swift`, `Today/Demo/...`
- 변경:
  - 상태 `enum State { loading, loaded(CountryDetail, date: LocalDate), failed }`
  - `load()` 의 순서:
    1. `cachedCountry(on: today)` → `cachedDetail` 이 있으면 바로 보여 준다.
    2. `refreshCountry` → iso2 가 같으면 `refreshDetail` 로 내용을 바꾸고, 다르면 새 나라를 받아 바꾼다.
    3. 실패하면 저장본이 있을 때 그대로 두고, 없을 때만 `failed` 로 둔다. 재시도 버튼은 `AppStatusViews` 를 쓴다.
  - `.task`, 활성화(`scenePhase`), `NSCalendarDayChanged` 때 다시 읽는다.
  - 기도 버튼은 C 단계 전까지 지금처럼 화면 상태로 둔다.
  - 언어는 `AppPreferencesControlling.language`
- 검증: VM 테스트로 다음을 확인한다.
  - 저장본이 있으면 먼저 보이고 서버 값으로 바뀐다.
  - 서버의 나라가 다르면 바뀐다.
  - 서버 실패 + 저장본 있음 → loaded 유지
  - 서버 실패 + 저장본 없음 → failed
  - 날짜가 바뀌면 다시 읽는다.

#### B5. 세계 탭과 국가 상세 ViewModel
- 파일: `World/Sources/WorldViewModel.swift`·`CountryDetailViewModel.swift`(새 파일), `WorldView.swift`, `CountryDetailView.swift`, `World/Project.swift`, `World/Tests/…ViewModelTests.swift`, `App/Sources/DI/AppContainer+World.swift`, `World/Demo/...`
- 변경:
  - 세계: `cachedStats`·`cachedCountries` 를 먼저 보이고, 둘 다 `refresh…`. 현황이 없으면 카드 자리에 불러오는 중 / 실패 표시를 둔다(`AppStatusViews`).
  - 상세: `cachedDetail` → `refreshDetail`. 언어가 바뀌면 다시 읽는다.
  - 핀은 C 단계 전까지 지금처럼 둔다.
  - 딥링크 iso2 검증: `WorldRoute(pathComponents:)` 에서 대문자로 바꾸고 A~Z 두 글자만 받는다. deferred-fixes 의 딥링크 첫 항목을 지운다.
- 검증: VM 테스트(저장본 먼저, 실패 분기). `WorldRoute` 경로 테스트에 소문자·세 글자·숫자 케이스를 더한다.

#### B6. 설정 ViewModel(버전 줄·화면 모드·언어)
- 파일: `Settings/Sources/SettingsViewModel.swift`·`LanguageSelectionViewModel.swift`·`VersionStatus.swift`(새 파일), `SettingsView.swift`, `LanguageSelectionView.swift`, `AppearanceModePicker.swift`, `Settings/Project.swift`, `Settings/Tests/…`, `App/Sources/DI/AppContainer+Settings.swift`
- 변경:
  - `VersionStatus` 는 `updateAvailable(current, latest, storeURL)` / `upToDate(current)` / `unknown(current)` 셋이고, `cachedConfig()` 와 설치 버전(`AppVersion`)으로 정한다. 업데이트가 있을 때는 줄 전체가 `openURL(storeURL)` 이다.
  - 화면 모드·언어는 `AppPreferencesControlling` 에 쓴다. 언어 화면에 다시 열기 안내 문구를 넣는다.
  - `SettingsSample` 을 지운다.
  - 오류 신고 줄은 F 단계까지 지금 그대로 두되 안내 문구("메일 앱이 열리고…")는 지운다.
- 검증: `VersionStatus` 테스트(낮음 → 업데이트, 같음·높음 → 최신, 설정 없음 → 현재만, 정책 없음 → 현재만). VM 테스트(모드 바꾸면 저장, 언어 바꾸면 저장)

#### B7. (C5 로 옮김)
- 샘플 정리는 C5 에서 한 번에 한다(2026-11-29 구현 중 결정). 이유:
  - `#Preview` 본문은 Release 에서도 컴파일된다. 샘플을 `#if DEBUG` 로만 감싸 본 실험에서 CountryProfile 프리뷰 13곳이 Release 빌드 오류를 냈다.
  - 워크스페이스 스킴이 데모 앱도 Release 로 빌드하는데, 데모가 샘플을 쓴다.
  - PR B 시점에는 앱의 나의 기도 탭이 `PrayedCountry`·`PrayerSummary` 샘플(→ `SampleDate`)을 아직 쓴다. 그래서 PR B 안에서는 "앱 심볼에 sample 없음"을 지킬 수 없다.

### PR C — iOS: 기도 기록과 핀

#### C1. 기도 기록 도메인과 통계
- 파일:
  - `Domain/Sources/PrayerRecord.swift`(iso2, date: LocalDate)
  - `PrayerRecordRepository.swift`(`records() -> [PrayerRecord]`, `hasPrayed(iso2:on:) -> Bool`, `record(iso2:on:) throws(PrayerRecordError)`)
  - `PrayerRecordError.swift`
  - `PrayerStatistics.swift`
  - `CountryCatalog.swift`(`totalCount = 197`)
  - `Domain/Testing/Sources/InMemoryPrayerRecordRepository.swift`
- 변경: `PrayerStatistics` 는 순수 함수다.
  - `summary(records:today:allCountryCount:calendar:) -> PrayerSummary`
    - 연속 기록은 오늘부터 거꾸로 센다. 오늘 기록이 없으면 어제부터 센다.
    - 최근 7일에서 첫 기록 이전 날은 `beforeStart`
    - 총 일수, 총 횟수, 나라 고유 수
  - `prayedCountries(records:calendar:) -> [PrayedCountry]`: 나라별 횟수와 마지막 날
- 검증: `PrayerStatisticsTests` 에서 다음을 확인한다.
  - 빈 기록
  - 오늘만
  - 어제까지 이어지고 오늘 없음 → 유지
  - 그저께에서 끊김 → 0
  - 같은 날 여러 나라 → 일수 1, 횟수 N
  - 최근 7일 `beforeStart`
  - 월말·윤년 경계

#### C2. 기도 기록 저장소(Data)
- 파일: `Data/Sources/LocalPrayerRecordRepository.swift`·`PrayerRecordSnapshot.swift`, `Data/Tests/LocalPrayerRecordRepositoryTests.swift`
- 변경: `KeyValueStore` 의 `SettingKey<[PrayerRecordSnapshot]>("prayerRecords", [])`. 같은 (iso2, date) 는 다시 저장하지 않는다. 읽기 실패는 보고하고 빈 기록으로 둔다. 이때 덮어쓰면 기록이 사라지므로, 읽기 실패 상태에서 쓰기는 거절하고 `PrayerRecordError` 를 낸다.
- 검증: 저장·중복 무시·읽기 실패 시 쓰기 거절·보고 테스트(`InMemoryKeyValueStore`)

#### C3. 핀 저장소
- 파일: `Domain/Sources/PinnedCountryRepository.swift`(`pinnedISO2s() -> [String]`, `setPinned(_:)`), `Data/Sources/LocalPinnedCountryRepository.swift`, 테스트·대역
- 변경: 순서를 유지하고 중복을 없앤다. 키는 `pinnedCountries`
- 검증: 저장소 테스트

#### C4. 화면 연결(오늘·상세·세계·나의 기도)
- 파일: `TodayViewModel`·`CountryDetailViewModel`·`WorldViewModel`, `MyPrayer/Sources/MyPrayerViewModel.swift`·`PrayedCountriesViewModel.swift`(새 파일), `MyPrayerView.swift`, `PrayedCountriesView.swift`, `App/Sources/DI/AppContainer+*.swift`, `AppContainer.swift`
- 변경:
  - 기도 버튼 → `record(iso2:on: today)`. 상태는 `hasPrayed`. 완료 시 `AccessibilityNotification.Announcement` 로 알린다. 저장이 실패하면 토스트(`AppToast`)를 띄우고 버튼은 그대로 둔다.
  - 핀은 `WorldViewModel` 과 `CountryDetailViewModel` 이 같은 저장소를 쓴다. 세계 탭이 나타날 때 다시 읽는다.
  - 나의 기도는 나타날 때 `PrayerStatistics` 로 요약을 계산한다. 분모는 `cachedCountries()?.count ?? CountryCatalog.totalCount`
  - 기도 저장 뒤 알림을 다시 예약하는 훅은 D1 에서 채운다. 지금은 App 의 데코레이터 자리만 둔다.
- 검증: VM 테스트에서 다음을 확인한다.
  - 기도 → 저장되고 상태가 바뀐다.
  - 다시 눌러도 한 번만 저장된다.
  - 다음 날에는 다시 누를 수 있다.
  - 핀을 바꾸면 저장되고 순서가 유지된다.
  - 나의 기도 요약이 계산된다.
  - 시뮬레이터에서 오늘 기도 → 나의 기도 반영 → 앱 재실행 후 유지를 확인한다.
- deferred-fixes 의 "기도 완료 VoiceOver" 항목을 지운다.

#### C5. 샘플 정리(B7 포함)
- 파일:
  - `Domain/Sources/{CountryDetail,CountrySummary,WorldStats,PrayedCountry,PrayerSummary}+Sample.swift`, `SampleDate.swift`
  - 샘플을 쓰는 `#Preview` 가 있는 파일. B 종료 시점 기준 12개:
    - CountryProfile: `CountryInfoCard`, `CountryProfileView`, `CountrySourceFooter`, `CountryTitleView`, `ReligionBarView`, `ReligionLegendView`
    - MyPrayer: `MyPrayerView`, `PrayedCountriesCard`, `PrayedCountriesView`, `StreakCard`
    - World: `WorldSummaryCard`
    - DesignSystem 데모: `DisplayCatalog`
  - 피처 데모 앱(`*/Demo/Sources/*DemoApp.swift`), `PrayedCountrySortTests`, 샘플을 쓰는 테스트(`TodayViewModelTests`, `CountryDetailViewModelTests` 등)
- 변경:
  - 샘플은 C4 뒤 앱 타깃이 더는 쓰지 않는다. 그 상태에서 Release 에서 빼는 방식을 정한다.
  - 후보는 둘이다.
    - (가) 샘플을 Domain 에 두고 `#if DEBUG` 로 감싼다. 샘플을 쓰는 `#Preview` 와 데모의 샘플 사용 부분도 `#if DEBUG` 로 감싼다.
    - (나) 샘플을 `DomainTesting` 으로 옮긴다. 테스트·데모는 이미 `DomainTesting` 에 의존한다. 프리뷰는 Release 에서 빠지지 않으므로 이 경우 프리뷰용 값을 따로 정해야 한다.
  - 모듈 본체에 `DomainTesting` 의존을 넣지 않는다.
  - deferred-fixes 의 "샘플 데이터 제거" 항목은 D 단계에서 `ReminderTimes` 까지 끝난 뒤 지운다.
- 검증: Release 빌드(`xcbuild.sh build -configuration Release`, 데모 앱 포함) 통과, 앱 바이너리 심볼에 `sample` 이 없다(`nm`), 테스트 통과, `tuist inspect dependencies --only implicit` 통과

### PR D — iOS: 기도 알림과 긴급 푸시

#### D1. 알림 설정과 예약
- 파일:
  - `Domain/Sources/ReminderSettings.swift`(isEnabled 기본 true, times 기본 3개, 최대 3개)
  - `ReminderTime.swift`(hour, minute. MyPrayer 에서 Domain 으로 옮긴다)
  - `ReminderSettingsRepository.swift`
  - `ReminderScheduling.swift`(`authorization() async -> ReminderAuthorization`, `requestAuthorization() async -> Bool`, `apply(_ plan: [ReminderRequest]) async`)
  - `ReminderPlanner.swift`(순수 함수)
  - `Data/Sources/LocalReminderSettingsRepository.swift`
  - `App/Sources/Reminders/UserNotificationReminderScheduler.swift`(UNUserNotificationCenter 어댑터)
  - `App/Sources/Reminders/ReminderCoordinator.swift`
- 변경:
  - `ReminderPlanner.plan(settings:today:now:prayedToday:calendar:days: 14) -> [ReminderRequest]`
    - id 는 `reminder.<yyyy-MM-dd>.<HHmm>`
    - 오늘 지난 시각과 기도한 오늘은 뺀다.
    - 꺼져 있으면 빈 목록
  - `ReminderCoordinator`(@MainActor)는 기존 `reminder.` 접두사 요청을 모두 지우고 계획대로 다시 등록한다. 부르는 시점:
    - 활성화
    - 설정 변경
    - 기도 저장(C4 데코레이터)
    - `NSCalendarDayChanged`
  - 권한 요청: 첫 활성화 때 설정이 켜져 있고 상태가 `notDetermined` 면 요청한다(옵션 alert·sound).
- 검증: `ReminderPlannerTests` 에서 다음을 확인한다.
  - 14일 × 3 = 42 이하
  - 오늘 기도 → 오늘 것 없음
  - 지난 시각 제외
  - 꺼짐 → 빈 목록
  - 같은 시각 두 개 → 하나
  - 자정 직전·직후

  코디네이터는 가짜 스케줄러로 테스트한다(지우고 다시 등록, 접두사 밖 요청은 두기).

#### D2. 알림 화면 연결
- 파일: `MyPrayer/Sources/ReminderSection.swift`·`ReminderViewModel.swift`(새 파일)·`ReminderTime.swift`(지움), `MyPrayerViewModel`
- 변경:
  - 토글과 시간은 저장소에 쓰고 코디네이터를 부른다. 피처는 Domain 의 `ReminderControlling`(@MainActor protocol)만 안다.
  - 권한이 거부되었으면 시간 목록 대신 "알림 권한이 꺼져 있어요" 줄과 '설정 열기'(`openNotificationSettingsURLString`)를 보여 준다. 토글을 켤 때 `notDetermined` 면 요청한다.
  - 같은 시각은 더하지 않는다.
  - `ReminderTimes` 샘플을 지우고, deferred-fixes 의 "샘플 데이터 제거" 항목을 지운다.
- 검증: VM 테스트(켜기 → 권한 요청, 거부 → 안내 상태, 시간 추가·삭제 → 저장·재예약, 최대 3개). 시뮬레이터에서 1~2분 뒤 시각으로 설정해 알림이 오는지, 기도한 뒤에는 안 오는지 확인한다.

#### D3. FCM 토픽과 swizzling 끄기
- 파일: `App/Project.swift`(Info.plist `FirebaseAppDelegateProxyEnabled = NO`), `App/Sources/AppDelegate.swift`, `App/Sources/Push/EmergencyTopicSubscriber.swift`(새 파일, `MessagingDelegate`), `App/Sources/DI/AppPreferences.swift`(B2 의 토픽 훅 채우기)
- 변경:
  - 시작할 때 `registerForRemoteNotifications()` 를 부르고, 받은 APNs 토큰을 `Messaging.messaging().apnsToken` 에 넘긴다.
  - 등록 토큰을 받으면 `emergency_<lang>` 을 구독하고, 구독한 토픽을 `KeyValueStore`(`subscribedTopic`)에 남긴다. 언어가 바뀌면 이전 토픽을 해지하고 새 토픽을 구독한다. 실패는 보고하고 다음 활성화 때 다시 한다.
  - Firebase 를 초기화하지 않았으면(테스트·설정 파일 없음) 아무것도 하지 않는다.
  - Debug 에서는 FCM 토큰을 `Logger` 로 남긴다.
  - 토픽 이름에 쓸 수 있는 문자는 확인하지 못했다. `zh-Hans` 의 `-` 가 되는지 Firebase 문서로 확인하고, 안 되면 서버(`Server/app/services/push.py`)의 토픽 이름과 맞춘다. 서버가 이미 쓰는 이름을 기준으로 한다.
- 검증: 토픽 이름 함수와 언어 교체 순서의 테스트(가짜 구독기). 기기에서 FCM 토큰으로 시험 메시지를 받는다(시뮬레이터는 안 될 수 있다).

#### D4. 긴급 푸시 탭 처리
- 파일: `App/Sources/Push/PushPayload.swift`, `App/Tests/PushPayloadTests.swift`, `App/Sources/AppDelegate.swift`
- 변경: `PushPayload.destination(from:) -> URL?` 로 바꾼다. `type == "emergency"` 이고 iso2 가 대문자 두 글자면 `allends://world/countries/{ISO2}` 를 돌려준다. URL 은 `DeepLink` 쪽 생성 함수가 있으면 그것을 쓰고 문자열로 조립하지 않는다(구현 중 확인).
- 검증: `PushPayloadTests` 를 새 형식으로 고친다(정상, type 다름, iso2 없음·소문자·세 글자, date 없음 → 그래도 연다). deferred-fixes 의 "푸시" 절을 지운다.

### PR E — iOS: 강제 업데이트·권장 업데이트·공지

#### E1. 게이트 판정
- 파일: `App/Sources/Gate/AppGateViewModel.swift`·`AppGate.swift`(새 파일), `App/Tests/AppGateViewModelTests.swift`, `App/Sources/DI/AppContainer.swift`(게이트 생성), `App/Sources/DI/AppContainer+Settings.swift`(`appVersion` 을 컨테이너로 옮김)
- 변경:
  - `enum AppGate { none, requiredUpdate(UpdatePolicy), blockingNotice(Notice), recommendedUpdate(UpdatePolicy), notice(Notice) }`
  - 우선순위는 결정 사항 표와 같다.
  - 권장 업데이트를 닫으면 그 `latestVersion` 을 `KeyValueStore`(`dismissedUpdateVersion`)에 기억한다. 더 새 버전이 나오면 다시 뜬다.
  - 닫을 수 있는 공지를 닫으면 `dismissNotice(id:)` 를 부르고 다음 공지를 본다.
  - 시작할 때 `cachedConfig()`, 활성화 때 refresher 가 넘긴 값, 그리고 다시 활성화될 때 지금 시각으로 다시 판정한다(공지 기간 끝남).
- 검증: 판정 테스트. 확인할 것:
  - 각 단계 우선순위
  - 닫은 권장 버전 / 더 새 버전
  - 닫을 수 없는 공지는 닫아도 남는다
  - 기간이 끝나면 사라진다
  - 설정이 없으면 none
  - 앱 버전을 해석하지 못하면 업데이트 요구 없음

#### E2. 게이트 화면과 루트 연결
- 파일: `App/Sources/Gate/AppGateView.swift`(새 파일), `App/Sources/AllEndsApp.swift`, `App/Sources/DI/AppActivationRefresher.swift`, `App/Tests/AppActivationRefresherTests.swift`, `App/Sources/Navigation/DeepLinkGate.swift`·`AppDelegate.swift`, `App/Resources/Localizable.xcstrings`, `App/Sources/DI/AppContainer.swift`(refresher 에 게이트 연결), `docs/deferred-fixes.md`(딥링크 항목 확인 후 지움), `App/Sources/Gate/AppGateDeepLinkGate.swift`·`App/Sources/Navigation/AppRouter.swift`(`dismissModal()`, 1라운드 리뷰), `App/Sources/Reminders/ReminderCoordinator.swift`(주석, 2라운드 리뷰)
- 변경:
  - `WindowGroup` 안에서 `RootView` 위에 `AppGateView` 를 `ZStack` 으로 덮는다(바탕 불투명, `accessibilityAddTraits(.isModal)`).
  - 화면 구성:
    - 강제: 제목·설명과 'App Store 열기'만 둔다.
    - 막는 공지: 제목·본문과, url 이 있으면 '자세히'
    - 권장: '업데이트'와 '나중에'
    - 일반 공지: '닫기'와 '자세히'
  - 공지 제목은 미리 모르는 글자라 세리프를 쓰지 않는다(기획서 서체 규칙).
  - 게이트가 뜰 때 라우터의 모달을 닫는다.
  - `AllowAllDeepLinkGate` 를 게이트 상태를 보는 구현으로 바꾼다. 막는 동안 받은 링크는 미뤘다가 풀린 뒤 연다. `AppRouter` 의 미루기(`markReady`/`resumePending`)를 재사용할 수 있으면 쓴다(구현 중 확인).
  - refresher 가 설정 결과를 게이트에 넘긴다. 실행 시점 테스트는 그대로 통과해야 하고, 넘기는지 확인하는 테스트를 더한다.
- 검증: 단위 테스트, 그리고 로컬에서 관리자 정책·공지로 시뮬레이터에서 네 가지 화면을 본다. 강제 업데이트 중에 딥링크를 열어도 이동하지 않는다.

### PR F — iOS: 오류 신고 (PR A 배포 뒤)

#### F1. 명세 동기화와 신고 저장소
- 파일:
  - `Modules/Core/Networking/OpenAPI/openapi.yaml`(스크립트 결과)
  - 생성 코드(직접 편집하지 않는다)
  - `Domain/Sources/ReportDraft.swift`·`ReportCategory.swift`·`ReportRepository.swift`·`ReportError.swift`
  - `Data/Sources/RemoteReportRepository.swift`
  - `Data/Tests/RemoteReportRepositoryTests.swift`
- 변경:
  - `Scripts/openapi-sync.sh` → `Scripts/openapi-generate.sh`
  - `submit(_ draft:) async throws(ReportError)` 의 에러는 `invalid`, `rateLimited`, `network`, `server`. 매핑은 `ServerErrorCode` 를 쓴다. 서버는 429 에 `Retry-After` 를 보내지만 생성 클라이언트의 default 응답은 헤더를 내주지 않아 값을 싣지 않는다(재시도 간격은 앱 쿨다운 60초가 맡는다).
  - 기기 정보는 App 이 주입한다: `utsname.machine`, `UIDevice.systemVersion`, `CFBundleShortVersionString`
  - 마지막 전송 시각은 `KeyValueStore`(`lastReportSentAt`)에 둔다.
- 검증: `StubAPI` 로 성공·422·429·네트워크 실패 매핑 테스트

#### F2. 신고 화면
- 파일: `SettingsInterface/Sources/SettingsRoute.swift`(`.report` 추가), `Settings/Sources/ReportView.swift`·`ReportViewModel.swift`·`ReportCountryPicker.swift`(새 파일), `SettingsView.swift`, `AppContainer+Settings.swift`, `Settings/Tests/ReportViewModelTests.swift`, `Settings/Resources/Localizable.xcstrings`
- 변경:
  - 종류 선택(필수)
  - 잘못된 정보일 때만 나라 선택: 저장된 나라 목록, 앱 언어 이름, 검색
  - 내용 입력(`TextEditor`, 남은 글자 수, 10자 미만이면 안내)
  - 자동으로 붙는 정보를 화면 아래에 보여 준다("앱 버전·iOS 버전·기기 모델·언어가 함께 전송돼요. 개인정보는 보내지 않아요").
  - 보내기 버튼(`AsyncButton`)은 입력이 유효하고, 보내는 중이 아니고, 60초가 지났을 때만 누를 수 있다.
  - 성공하면 토스트를 띄우고 이전 화면으로 돌아간다. 실패하면 입력을 남기고 이유별 문구를 보여 준다(429 는 "잠시 후 다시").
  - 작성 중에 뒤로 가면 확인한다.
  - 설정의 '오류 신고' 줄이 이 화면을 연다.
- 검증: VM 테스트에서 다음을 확인한다.
  - 길이 경계 9/10/1000/1001(공백만 있으면 0자)
  - 종류에 따른 나라 초기화
  - 쿨다운
  - 중복 탭 → 한 번 전송
  - 실패 → 입력 유지

  시뮬레이터에서 운영 서버로 한 건 보낸 뒤 관리자 페이지에서 확인하고 처리 표시를 한다.

## 테스트 전략

- **순수 함수(가장 촘촘하게):** `PrayerStatistics`, `ReminderPlanner`, `VersionStatus`, `AppGate` 판정, `PushPayload.destination`, `CountrySection`·`IndexKey` locale 케이스, `WorldRoute` 경로 검증, 신고 입력 검증
- **저장소(Data):** `InMemoryKeyValueStore` 로 기도 기록·핀·알림 설정·토픽·신고 쿨다운을 검사한다. 확인할 것:
  - 저장
  - 중복
  - 읽기 실패 시 보고
  - 기도 기록은 읽기 실패 시 쓰기 거절
- **ViewModel:** 피처 `*Tests` 에서 Domain 대역으로 검사한다. 확인할 것:
  - 저장본 먼저 → 서버 값
  - 실패 분기
  - 기도 하루 1회
  - 날짜 변경
  - 핀 공유
  - 알림 권한 분기
  - 신고 제출 흐름
- **App:**
  - `AppActivationRefresherTests` 의 기존 4개 시점 테스트는 그대로 통과해야 한다. 게이트 전달과 "지금 실행" 진입점 테스트를 더한다.
  - `PushPayloadTests` 는 새 형식으로 바꾼다.
  - `AppGateViewModelTests`, `AppPreferences` 테스트, `ReminderCoordinator` 테스트를 더한다.
- **서버:** pytest(신고 저장·검증·제한·관리자·정리), Worker `npm test`(POST 경로 규칙·크기·Content-Type)
- **고칠 기존 테스트:** `PrayedCountrySortTests`(샘플 위치 이동), `ComponentSnapshotTests`(샘플 위치), `CountrySectionTests`·`IndexKeyTests`(locale 인자), `PushPayloadTests`, 피처 데모 앱의 init 시그니처
- **수동 확인(시뮬레이터):**
  - 오프라인 실행(저장본 표시)
  - 자정 넘기기(시뮬레이터 시계)
  - 다크 모드(시트 포함)
  - 언어 변경 후 국가명·색인
  - 로컬 알림 도착과 건너뛰기
  - 게이트 네 종류
  - 신고 전송

  원격 푸시는 실기기에서 확인한다.

## 위험 요소

| 위험 | 가능성 | 대응 |
|---|---|---|
| 기도 기록을 읽지 못한 채 덮어써 기록이 사라진다 | 낮음 | 읽기 실패 상태에서는 쓰기를 거절한다(C2). 테스트로 고정한다. |
| 14일 넘게 앱을 열지 않으면 알림이 끊긴다 | 중간 | 결정으로 받아들인다. 대기 한도 안에서 일수를 늘리려면 시간 수에 맞춰 `64 / 시간 수` 로 계산하는 것도 가능하다(구현 중 판단, 기본 14). |
| FCM 토픽 이름에 `zh-Hans` 같은 문자가 허용되지 않는다 | 중간 | D3 에서 확인하고, 서버의 토픽 이름과 맞춘다. 서버가 기준이다. |
| swizzling 을 끈 뒤 APNs 토큰 전달이 빠져 푸시가 오지 않는다 | 중간 | 실기기에서 FCM 토큰 시험 메시지로 확인한 뒤 PR 을 닫는다. |
| `preferredColorScheme` 이 시트·메일·DatePicker 팝오버에 적용되지 않는다 | 중간 | 창의 `overrideUserInterfaceStyle` 로 바꾼다(B2 에서 확인). |
| 게이트가 열린 시트 아래에 깔린다 | 중간 | 게이트가 뜰 때 모달을 닫는다. 그래도 남으면 별도 `UIWindow`(높은 windowLevel)로 바꾼다. |
| 앱 언어를 바꿔도 문구는 다음 실행까지 그대로라 섞여 보인다 | 높음(예정된 동작) | 언어 화면에 안내 문구를 둔다. 번역 단계 전까지는 문구가 한국어뿐이라 차이가 드러나지 않는다. |
| 신고 스팸 | 중간 | Worker(IP 60초 3회·8KB) + 서버(IP 하루 10, 전체 하루 500) + 앱 쿨다운. 넘치면 서버 설정값으로 낮춘다. |
| 샘플을 Testing 으로 옮기면 데모·프리뷰·스냅샷 의존이 꼬인다 | 중간 | C5 에서 Tuist 구성을 먼저 확인한다. `#Preview` 는 Release 에서도 컴파일된다(B 구현 중 확인). `tuist inspect dependencies --only implicit` 를 통과시킨다. |
| `AppPreferences`(@MainActor)를 Sendable 프로토콜에 맞추다 격리 오류가 난다 | 중간 | 피처용 `AppPreferencesControlling` 은 `@MainActor` 프로토콜로 두고, 기존 `AppLanguageRepository`(Sendable, 동기)는 그대로 둔다. |
| 운영 서버 하나를 개발 앱도 써서 시험 신고가 실제 데이터에 섞인다 | 높음 | 시험 신고는 관리자 페이지에서 처리 표시한다. 필요하면 내용 앞에 `[test]` 를 붙인다. |

## 롤백

- PR 마다 따로 되돌릴 수 있다. 의존 순서는 A → F, B → C → D, B → E 다.
- **A(서버):** 마이그레이션 `0009` downgrade 후 배포를 되돌린다. Worker 규칙을 되돌리면 `/v1/reports` 는 다시 405 가 된다. 앱 F 를 배포하지 않았다면 사용자 영향은 없다.
- **B~F(iOS):** 출시 전이라 커밋 되돌리기로 충분하다. 새 저장 키(`prayerRecords`, `pinnedCountries`, `reminderSettings`, `appearanceMode`, `subscribedTopic`, `dismissedUpdateVersion`, `lastReportSentAt`)는 남아도 해가 없다. 출시 뒤 되돌릴 때는 키를 그대로 두어 다음 버전이 다시 읽게 한다.
- **D 를 되돌릴 때:** 등록된 `reminder.` 알림이 남는다. 되돌린 버전에서 시작할 때 `reminder.` 접두사 대기 알림을 지우는 한 줄을 넣는다. FCM swizzling 설정도 함께 되돌린다.
