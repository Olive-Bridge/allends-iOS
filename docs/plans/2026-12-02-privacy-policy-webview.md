# 개인정보 처리방침을 앱 안 웹뷰로 열기

## 목표
- 설정 › 정보 › 개인정보 처리방침 줄을 누르면 Safari 로 나가지 않고, 설정 탭 스택에 **push** 된 화면 안에서 처리방침 페이지(`https://olivebridge.net/allends/privacy?lang=<앱 언어>`)가 보인다.
- 화면은 내비게이션 제목 "개인정보 처리방침"(inline)과 기본 뒤로 가기 버튼을 갖고, 가장자리 스와이프로 설정으로 돌아간다.
- 로딩 중에는 로딩 표시, 오프라인이면 오프라인 상태 화면, 그 밖의 실패(HTTP 4xx·5xx 포함)면 오류 상태 화면이 보이고, 두 상태 화면 모두 "다시 시도"로 다시 불러온다.
- 처리방침 페이지 안의 같은 호스트 링크(언어 바꾸기 `?lang=…`, `support.html`)는 웹뷰 안에서 이동하고, 다른 호스트 링크(Google·Cloudflare·Databricks 처리방침, `mailto:`)는 시스템이 연다(Safari·메일).
- 7개 언어 모두 앱 언어에 맞는 `lang` 으로 열린다.
- 빌드·전체 테스트 통과, SwiftLint error 없음.

## 범위 밖
- 다른 바깥 링크(데이터 출처 Joshua Project, 미전도 정의, App Store 업데이트)는 지금처럼 `Link`/`openURL` 로 연다.
- 웹뷰를 공용 모듈(DesignSystem 등)로 일반화하지 않는다. 이번에는 Settings 모듈 안에 둔다.
- 처리방침 페이지(`docs/site/allends/*`) 내용·호스팅.
- iOS 26 의 SwiftUI `WebView`·`openURL(prefersInApp:)` 는 쓰지 않는다.

## 전제
구현 세션은 이 문서만 읽는다.

- 최소 지원 버전 iOS 17.0, Swift 6.0(`Tuist/ProjectDescriptionHelpers/AppConstants.swift`). 외부 SPM 의존성 추가 없음.
- **API**: WebKit `WKWebView`(iOS 8.0+), `WKNavigationDelegate`, `WKWebViewConfiguration`, `WKWebsiteDataStore.nonPersistent()`(iOS 9.0+)를 SwiftUI `UIViewRepresentable` 로 감싼다. 최소 지원 버전 안이라 버전 분기·폴백이 필요 없다.
  - SwiftUI `WebView`(WebKit)는 **iOS 26.0+** 라 쓰지 않는다(https://developer.apple.com/documentation/webkit/webview-swift.struct).
  - `WKWebView`: https://developer.apple.com/documentation/webkit/wkwebview
- 권한 키·ATS 예외 필요 없음(https).
- **변경 지점**
  - `Modules/Features/Settings/Sources/SettingsView.swift`
    - `:60` `InfoSection(versionStatus: viewModel.versionStatus, language: viewModel.language)` — 처리방침 줄이 `language` 를 받는 곳
    - `:127-147` `InfoSection` — `:146` 에서 `PrivacyPolicyRow(language: language)` 를 만든다
    - `:213-234` `PrivacyPolicyRow` — 지금 `Link(destination:)` + 오른쪽 `Image(.externalLink)`(accent)
    - `SettingsView` 는 이미 `router: any Routing` 을 갖고 `router.push(SettingsRoute.language)` 를 쓴다
    - 파일 맨 위 주석: 묶음마다 작은 `View` 로 나눈다(한 body 에 펼치면 디버그 빌드 스레드 스택이 넘친다, EXC_BAD_ACCESS)
  - `Modules/Features/Settings/Sources/PrivacyPolicyLink.swift:12-18` — `PrivacyPolicyLink.url(language:) -> URL?`(internal). 주소 상수 `Address.privacyPolicy`
  - `Modules/Features/Settings/Interface/Sources/SettingsRoute.swift:11-18` — case `.main` `.language` `.report`. Interface 는 `Navigation` 에만 의존하므로 **Route 에 `AppLanguage` 를 실을 수 없다**
  - `App/Sources/DI/AppContainer+Settings.swift:30-47` — `makeView(for: SettingsRoute, router:)` exhaustive switch. `preferences.language`(`App/Sources/DI/AppPreferences.swift:23`) 로 앱 언어를 얻는다
  - `Modules/Features/Settings/Demo/Sources/SettingsDemoApp.swift:32-47` — 데모의 같은 switch. `preferences` 대역이 있다
  - `Modules/Core/DesignSystem/Sources/Views/AppIcon.swift` — 이 브랜치에서 더한 `case externalLink = "arrow.up.right"`(지금 `PrivacyPolicyRow` 만 쓴다)
  - 상태 화면: `AppLoadingView()`, `AppStatusView.offline(retry:)`, `AppStatusView.error(title:message:retry:)`(`Modules/Core/DesignSystem/Sources/Views/AppStatusViews.swift`). 문구는 DesignSystem 이 갖고 있어 새 문구가 필요 없다. 사용 예: `Modules/Features/Today/Sources/TodayView.swift:45,53`
- **알려진 함정**
  - WKWebView 는 HTTP 404·500 을 탐색 실패로 보지 않는다. `decidePolicyFor navigationResponse` 에서 메인 프레임 `HTTPURLResponse.statusCode >= 400` 이면 실패로 다룬다(호스팅 전에는 404 가 난다).
  - 새 탐색이 이전 탐색을 끊으면 `NSURLErrorCancelled(-999)` 로 `didFail` 이 온다. 실패로 보이지 않게 거른다.
  - `didFailProvisionalNavigation`(연결 전 실패)과 `didFail`(로드 중 실패)을 모두 받는다.
  - 다크 모드: 페이지 CSS 가 `prefers-color-scheme` 을 지원한다. 로딩 전 흰 화면이 번쩍이지 않게 `isOpaque = false`, 배경 투명으로 두고 SwiftUI 배경(`theme.colors.background`)을 깐다.
  - `allowsBackForwardNavigationGestures` 는 끈다(기본값 false). 켜면 가장자리 스와이프가 내비게이션 pop 과 겹친다.
  - Swift 6: Coordinator(델리게이트)는 `@MainActor final class … NSObject, WKNavigationDelegate`. WebKit 델리게이트는 메인 액터에서 불린다.
  - 정적 프레임워크인 Settings 에서 `import WebKit` 이 자동 링크되는지: **구현 중 확인**(안 되면 `Project.swift` 에 `.sdk(name: "WebKit", type: .framework)` 추가).

## 결정 사항
| 결정 | 선택 | 이유 |
|---|---|---|
| 웹뷰 구현 | `WKWebView` 를 `UIViewRepresentable` 로 감싼다 | 사용자 선택. iOS 17 에서 한 경로로 돌고, 화면을 앱 스타일(내비게이션 바·상태 화면)로 맞출 수 있다. SwiftUI `WebView` 는 iOS 26+ |
| 표시 방식 | `SettingsRoute.privacyPolicy` 를 더해 `router.push` | 사용자 선택(네비게이션 push). 언어·오류 신고와 같은 경로라 딥링크·탭 전환 때 라우터가 스택을 정리한다 |
| 언어 전달 | Route 에는 값 없이 `.privacyPolicy` 만 두고, App 이 `preferences.language` 로 화면을 만든다 | Interface 는 Domain 을 모른다. App 은 이미 언어의 단일 출처를 갖고 있다 |
| 화면 공개 타입 | `public struct PrivacyPolicyView`, `public init(language: AppLanguage)`. URL 조립(`PrivacyPolicyLink`)은 internal 로 둔다 | 기존 `LanguageSelectionView`·`ReportView` 처럼 App 이 Settings 의 공개 뷰를 만든다. 주소 상수는 Settings 안에 둔다 |
| 웹 데이터 저장 | `WKWebsiteDataStore.nonPersistent()` | 쿠키·캐시를 기기에 남기지 않는다. 처리방침 1회 읽기에 저장이 필요 없고, 처리방침 2절("기기에만 저장되는 정보")에 새 항목이 생기지 않는다 |
| 링크 정책 | 같은 호스트(`olivebridge.net`)의 https 메인 프레임 이동은 허용(http 는 ATS 가 막으므로 바깥으로), 그 밖(다른 호스트, `mailto:` 등)은 취소하고 SwiftUI `openURL` 로 넘긴다 | 언어 바꾸기·지원 페이지는 안에서, 외부 처리방침·메일은 시스템 앱으로. `UIApplication.shared` 대신 주입받은 클로저를 쓴다(싱글턴 의존 금지 규약) |
| 실패 분류 | `URLError` 중 `.notConnectedToInternet`, `.networkConnectionLost`, `.dataNotAllowed`, `.internationalRoamingOff` → 오프라인. `-999 cancelled` → 무시. 그 밖과 HTTP ≥ 400 → 오류 | 기존 오늘·세계 화면과 같은 상태 화면을 쓴다 |
| 줄 모양 | `PrivacyPolicyRow` 를 언어 줄처럼 `Button` + `SettingsChevron()` 으로 바꾼다 | 앱 안 화면 이동이라 chevron 이 맞다. ↗ 표지는 바깥 링크 뜻이 된다 |
| `AppIcon.externalLink` | 지운다 | 이 브랜치에서 처리방침 줄 하나 때문에 더했고, 이제 쓰는 곳이 없다 |
| 새 문구 | 더하지 않는다 | 제목은 기존 키 "개인정보 처리방침", 상태 화면 문구는 DesignSystem 기본값. 따라서 `font-subset.sh` 를 다시 돌리지 않는다 |
| 순수 로직 분리 | 링크 판단(`WebLinkPolicy`)과 실패 분류(`WebLoadFailure`)를 WebKit 없이 테스트 가능한 타입으로 뺀다 | 델리게이트는 얇게 두고 분기는 단위 테스트로 고정한다 |

## 변경 계획
각 단계는 독립적으로 빌드가 통과하고 커밋 하나 분량이다.

### 1. 링크 판단·실패 분류 로직
- 파일:
  - `Modules/Features/Settings/Sources/WebLinkPolicy.swift`(신규)
  - `Modules/Features/Settings/Sources/WebLoadFailure.swift`(신규)
  - 테스트 `Modules/Features/Settings/Tests/WebLinkPolicyTests.swift`, `WebLoadFailureTests.swift`(신규)
- 변경:
  - `enum WebLinkPolicy` — `static func decision(for url: URL, allowedHost: String) -> Decision`. `Decision` 은 `.allow` / `.openExternally`. 판단 기준: 스킴이 `https` 이고 `url.host()` 가 `allowedHost` 와 같으면(대소문자 무시) `.allow`, 아니면 `.openExternally`.
  - `enum WebLoadFailure: Equatable` — `.offline`, `.failed`.
    - `static func classify(_ error: any Error) -> WebLoadFailure?`: 취소(-999)면 `nil`, 오프라인 코드면 `.offline`, 그 밖은 `.failed`.
    - `static func classify(statusCode: Int) -> WebLoadFailure?`: ≥ 400 이면 `.failed`, 아니면 `nil`.
  - 상수(코드 값 목록, 400 경계)는 각 파일 하단 `private enum` 에 둔다.
- 검증: 새 테스트 통과, 빌드 통과.

### 2. 처리방침 웹뷰 화면
- 파일:
  - `Modules/Features/Settings/Sources/PrivacyPolicyWebView.swift`(신규, internal `UIViewRepresentable`)
  - `Modules/Features/Settings/Sources/PrivacyPolicyView.swift`(신규, public)
  - `Modules/Features/Settings/Sources/PrivacyPolicyLink.swift`(호스트 상수 노출)
- 변경:
  - `PrivacyPolicyLink` 에 `static let allowedHost`(=`olivebridge.net`, `Address` 에서 URL 의 host 로 얻거나 상수로 둔다)를 더한다.
  - `PrivacyPolicyWebView: UIViewRepresentable`
    - 입력: `url: URL`, `allowedHost: String`, `reloadToken: Int`, `onStateChange: (PageState) -> Void`, `openExternally: (URL) -> Void`
    - `makeUIView` 는 `WKWebViewConfiguration`(`websiteDataStore = .nonPersistent()`)로 만들고 `isOpaque = false`, `backgroundColor = .clear`, `scrollView.backgroundColor = .clear` 로 둔 뒤 `load(URLRequest(url:))` 한다.
    - `updateUIView` 는 `reloadToken` 이 바뀌었을 때만 다시 load 한다. 마지막 토큰은 Coordinator 가 기억한다.
    - `@MainActor final class Coordinator: NSObject, WKNavigationDelegate` 가 다섯 가지를 처리한다.
      - `decidePolicyFor navigationAction`: 메인 프레임이고 `WebLinkPolicy` 가 `.openExternally` 면 `.cancel` 하고 `openExternally(url)` 을 부른다. 서브프레임·리소스는 허용한다.
      - `decidePolicyFor navigationResponse`: 메인 프레임 `HTTPURLResponse` 의 `WebLoadFailure.classify(statusCode:)` 가 있으면 `.cancel` 하고 `.failed(...)` 를 알린다.
      - `didStartProvisionalNavigation` → `.loading`
      - `didFinish` → `.loaded`
      - `didFailProvisionalNavigation`, `didFail` → `classify(error)` 가 nil 이 아니면 실패를 알린다.
    - `PageState` 는 `.loading`, `.loaded`, `.failed(WebLoadFailure)` 이고, 이 파일 또는 `PrivacyPolicyView` 안의 internal enum 으로 둔다.
  - `public struct PrivacyPolicyView: View`, `public init(language: AppLanguage)`
    - `@State` 는 `state: PageState = .loading`, `reloadToken = 0`, `@Environment(\.openURL)` 이다.
    - 본문은 `ZStack` 이다. 맨 아래 `theme.colors.background`, 그 위에 웹뷰(`.failed` 면 숨김)를 둔다.
      - `.loading` 이면 `AppLoadingView()` 오버레이
      - `.failed(.offline)` 이면 `AppStatusView.offline { reloadToken += 1 }`
      - `.failed(.failed)` 이면 `AppStatusView.error { reloadToken += 1 }`
      - 다시 시도할 때 `state = .loading` 으로 둔다.
    - `.navigationTitle(String(localized: "개인정보 처리방침", bundle: .localizedModule))`, `.navigationBarTitleDisplayMode(.inline)` 를 붙인다.
    - URL 이 nil 이면(`PrivacyPolicyLink.url` 실패) 웹뷰 없이 `AppStatusView.error` 를 보이고, 재시도는 같은 결과라 화면만 유지한다. 실제로는 상수 URL 이라 오지 않는 경로라 주석으로 남긴다.
    - 작은 `View` 로 나눈다(스택 제약).
  - `import WebKit` 자동 링크 여부를 확인한다. 안 되면 `Modules/Features/Settings/Project.swift` 의 `dependencies` 에 `.sdk(name: "WebKit", type: .framework)` 를 더한다(구현 중 확인).
- 검증: 빌드 통과. 아직 진입점이 없으므로 동작 확인은 3단계에서 한다.

### 3. 설정에서 push 로 연결
- 파일:
  - `Modules/Features/Settings/Interface/Sources/SettingsRoute.swift`
  - `App/Sources/DI/AppContainer+Settings.swift`
  - `Modules/Features/Settings/Demo/Sources/SettingsDemoApp.swift`
  - `Modules/Features/Settings/Sources/SettingsView.swift`
  - `Modules/Core/DesignSystem/Sources/Views/AppIcon.swift`
- 변경:
  - `SettingsRoute` 에 `/// 개인정보 처리방침(앱 안 웹 화면).` `case privacyPolicy` 를 더한다.
  - `AppContainer+Settings.makeView` 에 `case .privacyPolicy: PrivacyPolicyView(language: preferences.language)` 를 더한다.
  - `SettingsDemoApp` switch 에 같은 case 를 더한다(데모의 `preferences.language`).
  - `SettingsView`
    - `InfoSection` 의 `language` 인자를 지우고 `openPrivacyPolicy: () -> Void` 를 받는다.
    - `SettingsView.body` 에서 `{ router.push(SettingsRoute.privacyPolicy) }` 를 넘긴다.
    - `PrivacyPolicyRow` 는 `let open: () -> Void` 를 받는 `Button` + `SettingsRow(title:) { SettingsChevron() }` + `.buttonStyle(.plain)` 로 바꾼다. 주석은 "앱 안 웹 화면으로 push 한다"로 고친다.
    - `SettingsView` 가 더 이상 `viewModel.language` 를 쓰지 않으면 그 사용처가 남는지 확인한다(`SettingsViewModel.language` 는 `LanguageSection` 이 쓴다, 지우지 않는다).
  - `AppIcon` 에서 `case externalLink` 와 주석을 지운다.
- 검증:
  - 빌드·전체 테스트 통과, `swiftlint lint --quiet | grep ': error:'` 출력 없음.
  - 시뮬레이터에서 설정 › 개인정보 처리방침을 눌러 확인한다.
    - push 되고 제목·뒤로 가기가 보이며, 스와이프로 돌아간다.
    - 호스팅 전이면 404 → 오류 화면 → 다시 시도로 다시 불러온다.
    - 비행기 모드면 오프라인 화면이 나온다.
    - 호스팅 후라면 언어 링크는 안에서, 외부 링크는 Safari 로 열린다.
    - 다크 모드에서 흰 번쩍임이 없다.

## 테스트 전략
- 신규 `WebLinkPolicyTests`
  - 같은 호스트 https → `.allow`
  - 같은 호스트에 쿼리만 다른 경우(`?lang=en`) → `.allow`
  - 호스트 대소문자가 다른 경우 → `.allow`
  - 다른 호스트(`policies.google.com`) → `.openExternally`
  - `mailto:` → `.openExternally`
  - 같은 호스트지만 `https` 가 아닌 스킴(`http` 포함) → `.openExternally`
- 신규 `WebLoadFailureTests`
  - `URLError(.cancelled)` → nil
  - 오프라인 코드 네 개(arguments) → `.offline`
  - `URLError(.timedOut)`·`URLError(.badServerResponse)`·임의 `NSError` → `.failed`
  - statusCode 200·304 → nil, 404·500 → `.failed`
- 유지: `PrivacyPolicyLinkTests`(URL 조립)는 그대로 둔다.
- 영향 확인: `App/Tests/AppRouteTests.swift`·`AppRouterTests.swift` 가 `SettingsRoute` case 를 모두 나열하는지 **구현 중 확인**. 나열한다면 `.privacyPolicy` 를 더한다.
- 테스트하지 않는 것: `PrivacyPolicyWebView`·Coordinator 의 WebKit 연동(네트워크 의존). 시뮬레이터 수동 확인으로 대신한다.

## 위험 요소
| 위험 | 가능성 | 대응 |
|---|---|---|
| 처리방침이 아직 호스팅되지 않아 심사 때 404 가 보인다 | 높음(지금 상태) | 오류 화면으로 처리된다. 심사 제출 전에 호스팅을 마친다(인계 문서 3절) |
| `import WebKit` 이 정적 프레임워크에서 링크되지 않는다 | 낮음 | `Project.swift` 에 `.sdk` 를 더한다 |
| Swift 6 에서 Coordinator 의 델리게이트 격리 경고·오류 | 중간 | `@MainActor` 클래스로 두고, 비동기 정책 메서드(`decidePolicyFor … async`) 대신 완료 핸들러 시그니처를 써서 격리를 맞춘다. 막히면 구현 중 확인 |
| `updateUIView` 가 상태가 바뀔 때마다 불려 페이지를 다시 불러온다 | 중간 | `reloadToken` 비교로 바뀐 경우에만 load 한다 |
| 웹뷰 콘텐츠가 앱 글자 크기 설정을 따르지 않는다 | 확실 | 페이지는 브라우저 글꼴 크기를 쓴다. 이번 범위 밖으로 둔다 |
| 앱 언어를 바꾼 직후 열면 이전 언어로 열린다 | 낮음 | App 이 화면을 만들 때 `preferences.language` 를 읽으므로 push 시점의 언어를 쓴다 |

## 롤백
- 3단계 커밋만 되돌리면 진입점과 Route 가 빠지고 처리방침 줄이 이전(`Link` + ↗) 상태로 돌아간다. 1·2단계 타입은 쓰이지 않은 채 남는다.
- 완전히 되돌리려면 세 커밋을 모두 revert 한다. 새 의존성·스키마·저장 데이터가 없어 다른 정리는 필요 없다.
