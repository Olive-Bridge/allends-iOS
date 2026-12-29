# AllEnds

하루에 한 나라를 위해 기도하게 돕는 선교 기도 앱의 iOS 클라이언트. API 서버는 별도의 비공개 저장소이고,
앱은 공개 API(`https://allends-api.olivebridge.net/v1/...`)만 쓴다. 기획서와 서버는 로컬 작업 폴더의 `../Product`, `../Server` 에 둔다.

Tuist 로 모듈화한 iOS 앱 템플릿에서 시작했다. iOS 17 이상, Swift 6 언어 모드, Xcode 27.

Claude Code 설정(스킬·훅·빌드 스크립트)은 [.claude/README.md](.claude/README.md)에 따로 정리되어 있다.

코드는 [MIT 라이선스](LICENSE)다. 앱에 보여 주는 나라 수치는 Joshua Project 데이터이고, 이 저장소에는 들어 있지 않다.
제목 서체 Noto Serif KR·SC·TC 는 [SIL Open Font License 1.1](Modules/Core/DesignSystem/Resources/Fonts/OFL.txt)이고,
앱에서 쓰는 글자만 남긴 파일을 넣었다(`Scripts/font-subset.sh`).

## 제목 서체

제목 토큰(`display`, `titleLarge`, `titleMedium`)은 Noto Serif Bold, 나머지는 시스템 서체다(`AppFontProvider`).
서체 파일에는 7개 언어의 197개국 이름과 문자열 카탈로그(`*.xcstrings`)의 글자만 들어 있다(세 파일 합쳐 약 1.2MB).

- **문구를 더하거나 번역을 넣으면** `Scripts/font-subset.sh` 를 다시 돌리고 결과를 함께 커밋한다.
  돌리지 않으면 새 글자만 굵은 시스템 서체로 보인다.
- 서버에서 오는 문구(공지 제목 등)처럼 미리 알 수 없는 글자에는 세리프 토큰을 쓰지 않는다.
- 앱 언어가 간체면 SC, 번체면 TC, 그 밖은 KR 을 쓴다. `AllEndsApp` 이 앱 언어에 맞춰 `AppFontProvider(serifScript:)` 테마를 만든다.


## 처음 실행

```bash
mise install                 # tuist, swiftformat, swiftlint (버전은 mise.toml)
tuist install                # Tuist/Package.swift 의 외부 패키지
cp Configurations/ClientKeys.xcconfig.example Configurations/ClientKeys.xcconfig
tuist generate               # AllEnds.xcworkspace 생성 후 Xcode 로 연다
```

Firebase 설정 파일 두 개(개발 앱·정식 앱)는 저장소에 없다. Firebase 콘솔(`allends-960e3`)에서 받아
`App/Firebase/Debug/`, `App/Firebase/Release/` 에 둔다([App/Firebase/README.md](App/Firebase/README.md)). 없어도 빌드는 되고 Firebase 만 꺼진다.
실기기에 설치하려면 Xcode › 설정 › 계정에 Apple 개발자 팀(`4QUWH828P3`)의 Apple ID 로 로그인한다.

`*.xcodeproj`, `*.xcworkspace`, `Derived/` 는 생성물이라 커밋하지 않는다.
매니페스트(`Project.swift` 등)를 바꾸면 `tuist generate` 를 다시 실행한다.

LSP(정의 이동, 심볼 조회)를 쓰려면 머신마다 한 번 build server 를 설정한다.
`buildServer.json` 은 로컬 경로가 들어가 커밋하지 않는다.

```bash
brew install xcode-build-server
xcode-build-server config -workspace AllEnds.xcworkspace -scheme AllEnds-Workspace
```

**`tuist generate` 를 다시 돌린 뒤에는 이 명령도 다시 돌린다.** DerivedData 경로에
워크스페이스 해시가 들어가서, 재생성하면 새 디렉터리가 만들어지고 `buildServer.json` 은
옛날 것을 계속 가리킨다. 파일은 멀쩡히 있는데 심볼 조회만 조용히 실패하는 상태가 된다.

## 구조

```
App/                        앱 타깃. 모듈을 조립하는 곳
  Sources/DI/               AppContainer(구현 타입 생성), AppConfiguration(Info.plist 설정)
  Sources/Navigation/       탭, 탭별 스택, Route → 화면 매핑, 딥링크 해석
  Sources/Gate/             앱을 덮는 가운데 카드(강제·권장 업데이트, 공지)와 그동안 딥링크 미루기
  Sources/Push/             긴급 지정 푸시 payload 해석, 언어별 FCM 토픽 구독
  Sources/Reminders/        기도 알림 예약(로컬 알림, 14일 치)
  Sources/Diagnostics/      Firebase 초기화(FirebaseBootstrap), Crashlytics 싱크
  Firebase/                 빌드 설정별 GoogleService-Info.plist (저장소 제외)
Modules/
  Core/
    Domain/                 엔티티, 에러, Repository 프로토콜, 순수 규칙(종교 비율 묶기, 기도 통계, 알림 계획)
    Data/                   Repository 구현(서버 → 저장본 순서), DTO 변환, 저장본 정리
    Persistence/            기기 안 저장소: 키-값 설정(UserDefaults), 서버 응답 스냅샷(파일)
    CountryProfile/         오늘의 나라와 국가 상세가 함께 쓰는 나라 화면(정보 카드, 본문, 기도 버튼)
    Networking/             OpenAPI 생성 클라이언트(공개 API), 미들웨어(요청 ID·로그·재시도)
    Diagnostics/            진단 타입, 중복 억제 보고기, 로그 싱크 (+ DiagnosticsTesting: 스파이)
    Tracking/               이벤트 기록 프로토콜, 로그 기록기 (+ TrackingTesting: 스파이)
    FeatureFlags/           Bool 플래그 선언·조회 프로토콜, 기본값 제공자 (+ FeatureFlagsTesting: 스텁)
    Navigation/             Router(스택 상태), Routing(이동 요청) (+ NavigationTesting: SpyRouter)
    DesignSystem/           토큰, 컴포넌트 (+ DesignSystemDemo: 카탈로그 앱)
  Features/
    Today/                  오늘 탭 (오늘의 나라)
    World/                  세계 탭 (세계 현황, 국가 목록, 국가 상세 WorldRoute.country)
    MyPrayer/               나의 기도 탭 (기도 기록, 기도 알림)
    Settings/               설정 탭
                            각 피처는 Interface(Route) / 구현 / Tests / Demo
Configurations/             환경별 xcconfig (Debug, Release, ClientKeys)
Tuist/ProjectDescriptionHelpers/
  AppConstants.swift        앱 이름, 번들 ID 접두사, 배포 타깃
  Module.swift              모듈 목록과 경로, 의존 그래프
  Project+Templates.swift   feature / core / app 템플릿
  Settings+Common.swift     공통 빌드 설정
Scripts/
  openapi-sync.sh           서버 코드에서 공개 API 명세를 뽑는다(../Server 필요)
  openapi-generate.sh       명세로 Swift 클라이언트를 만든다(--check: 생성물 검사)
  font-subset.sh            제목 서체에서 쓰는 글자만 남긴다
  firebase-config.sh        (빌드 단계) 빌드 설정에 맞는 Firebase 설정 파일을 앱에 넣는다
  crashlytics-upload-symbols.sh  (빌드 단계) Release dSYM 업로드
  new-module.sh             모듈 추가
  rename.sh                 템플릿에서 앱 이름을 바꿀 때 쓴 스크립트
  coverage-summary.sh       (CI) 테스트 결과의 커버리지를 잡 요약 표로
  module-graph.sh           모듈 의존 그래프 SVG(docs/images/module-graph.svg)
  release-version.sh        (CI) 출시할 버전이 아직 출시하지 않은 버전인지 확인한다
  app-store-ipa.sh          (CI) 배포용으로 서명한 ipa 를 만들고 권한을 확인한다
  verify-templates.sh       (CI) new-module.sh 템플릿으로 만든 모듈이 빌드·테스트되는지
```

의존 방향과 각 모듈의 역할은 `Module.swift` 상단 주석이 기준이다.

모듈 의존 그래프(테스트 타깃·외부 패키지 제외)는 `Scripts/module-graph.sh` 가 `tuist graph` 로
`docs/images/module-graph.svg` 에 만든다(graphviz 필요: `brew install graphviz`). CI 가 최신인지 검사하지 않으므로
모듈이나 의존을 바꾸면 다시 돌려 함께 커밋한다.

## 화면 이동

MVVM + Router. 최상위는 TabView 이고, 탭마다 `Router` 하나와 `NavigationStack` 하나를 가진다.

```
WorldView.open(iso2)
  └─ router.push(WorldRoute.country(iso2:))  화면·뷰모델은 Routing 프로토콜만 안다
       └─ NavigationStack(path: $router.path)
            └─ .appDestinations(container)    App 이 Route 를 화면으로 바꾼다
                 └─ container.makeView(for: WorldRoute) → CountryDetailView
```

오늘 탭이나 나의 기도 탭에서 국가 상세로 갈 때도 `WorldRoute.country(iso2:)` 를 push 한다.
딥링크는 `allends://world/countries/KR` 이다. 탭 루트는 `allends://today`, `world`, `my-prayer`, `settings`.

나라 화면의 공유 버튼(`CountryShareButton`)은 `https://allends.olivebridge.net/world/countries/KR?lang=ko` 를 보낸다(`CountryShareLink`).
앱이 있으면 유니버설 링크로 같은 나라 화면이, 없으면 웹페이지(서버 저장소 `share/`)가 열린다. 다른 도메인의 웹 주소는 무시한다.

- Route 는 각 피처 Interface 의 `Hashable` enum 이다. 연관값에는 식별자만 담는다.
- 다른 피처로 갈 때도 그 피처 Interface 의 Route 를 push 한다. 피처끼리 구현을 import 하지 않는다.
- Router 는 push/pop 만 다룬다. 시트·다이얼로그는 각 화면이 자기 상태로 띄운다.

**화면을 추가할 때**

1. 피처 Interface 의 Route 에 case 를 더한다.
2. 뷰모델에서 `router.push(...)` 로 요청한다. 테스트는 NavigationTesting 의 `SpyRouter` 로 확인한다.
3. `App/Sources/DI/AppContainer+<Feature>.swift` 의 `makeView(for:)` 에 화면을 연결한다.
4. 새 피처라면 `App/Sources/Navigation/View+AppDestinations.swift` 에 그 Route 타입을 한 줄 등록한다.
   등록하지 않은 Route 는 push 해도 화면이 뜨지 않는다.

**탭을 추가할 때**는 `AppTab` 에 case 를, `TabRootView.root` 에 그 탭의 루트 화면을 더한다.

## 스킴

Tuist 는 프로젝트마다 스킴 하나를 만든다. 데모 타깃은 그 프로젝트 스킴의 실행 대상이다.

| 스킴 | 실행(⌘R) | 테스트(⌘U) |
| --- | --- | --- |
| `AllEnds` | 앱 | 앱 테스트와 UI 스모크 테스트 |
| `AllEnds-Workspace` | 앱 | 모든 모듈의 테스트와 앱 UI 스모크 테스트 (빌드는 앱·모듈·데모 앱만. `Scheme+Workspace.swift`. 배포 아카이브는 `AllEnds` 스킴으로) |
| `Today` · `World` · `MyPrayer` · `Settings` | 각 `<이름>Demo` | 각 `<이름>Tests` |
| `DesignSystem` | DesignSystemDemo (카탈로그) | DesignSystemTests |

**UI 스모크 테스트**(`App/UITests`, `AllEndsUITests`)는 앱을 실제로 띄워 네 탭 전환과
딥링크(`allends://world/countries/KR` → 세계 탭의 나라 화면)만 확인한다. 세부 분기는 유닛 테스트가 맡는다.
탭 라벨(한국어)로 찾으므로 실행 언어를 `ko` 로 고정한다. 탭 화면은 실제 운영 서버를 부르지만, 이 테스트는
탭 라벨과 화면 전환만 보므로 고정 데이터 없이 띄운다. 서버 응답 때문에 결과가 흔들리게 되면
실행 인자로 고정 데이터를 쓰게 하는 분기를 앱에 더한다(템플릿의 `-UITestStubItems` 방식).

```bash
./.claude/scripts/xcbuild.sh test -only-testing:AllEndsUITests
```

## 브랜치 규칙

`main` 은 스토어에 출시한 코드, `develop` 은 다음 버전에 들어갈 코드다. 둘 다 직접 커밋하지 않고 PR 로만 바꾼다(예외는 아래 "develop 자동 맞추기" 하나).

| 일 | 브랜치 | PR 대상 |
| --- | --- | --- |
| 평소 작업 | `develop` 에서 `feat/…`, `fix/…`, `chore/…` | `develop` |
| 출시 | `develop` | `main`. 머지한 뒤 출시한 커밋에 `v1.0.1` 처럼 태그를 단다 |
| 급한 수정 | `main` 에서 `hotfix/…` | `main`. `develop` 에 자동으로 들어가지 않았으면 `main` 을 `develop` 으로도 PR 을 올려 합친다 |

- `main` 과 `develop` 사이의 PR 은 "Create a merge commit" 으로 머지한다. "Squash" 로 합치면 두 브랜치의 기록이 어긋나 다음 PR 부터 충돌한다.
- GitHub 가 규칙을 강제한다. `main` 은 PR 과 CI 통과 없이는 바뀌지 않는다. `develop` 은 CI 를 통과한 커밋만 받고,
  "PR 필수"는 자동 맞추기를 위해 꺼 둔다(그래도 작업은 PR 로 합친다). `main` 으로 가는 PR 은
  `develop` 이나 `hotfix/…` 에서 온 것만 `main-source` 검사(`branch-rules.yml`)를 통과한다.
- 기본 브랜치는 `develop` 이다. 새 PR 과 Dependabot·Renovate 의 PR 이 `develop` 으로 간다.

### develop 자동 맞추기

PR 을 `main` 에 머지하면 `main` 에만 머지 커밋이 생겨, 내용이 같아도 GitHub 에 `main` 이 앞선 것으로 나온다.
그래서 `main` 의 CI 에서 `lint`·`build-test` 가 통과하면 `sync-develop` 잡이 `develop` 을 `main` 과 같은 커밋으로 옮긴다.

- 강제로 덮어쓰지 않는다. `develop` 에 `main` 에 없는 커밋이 있으면 건너뛰고, 다음 출시 때 맞춘다.
  출시 PR 을 머지한 뒤 이 잡이 끝날 때까지는 `develop` 에 다른 PR 을 머지하지 않는다.
- `hotfix/…` 도 `develop` 에 새 작업이 없으면 자동으로 들어간다. 건너뛰었으면 `main` 을 `develop` 으로 PR 을 올려 합친다.
- 끝나면 로컬 `develop` 에서 `git pull` 을 한다.
- `develop` 보호 규칙에서 "Require a pull request before merging" 이 켜져 있으면 이 잡이 실패한다. TestFlight 업로드에는 영향이 없다.

## CI

`.github/workflows/ci.yml` 이 PR 과 `main`·`develop` 푸시마다(그리고 Actions 탭의 수동 실행으로) 세 잡을 병렬로 돌린다.
`main` 푸시에서는 그 뒤에 `sync-develop` 이 돈다(위 "develop 자동 맞추기").
Tuist 계정·시크릿·저장소 변수가 없어도 그대로 동작한다.

| 잡 | 검사 |
| --- | --- |
| `lint` | swiftformat 포맷, SwiftLint(error 만 실패), OpenAPI 생성물이 명세와 일치하는지 |
| `build-test` | `tuist install` → `tuist generate` → 모든 모듈 테스트(Debug, 커버리지 수집) → 잡 요약에 커버리지 표 |
| `release-build` | 같은 셋업 → 의존성 검사(`tuist inspect dependencies`) → Release 빌드(`#if DEBUG` 분기 등 Release 에서만 나는 컴파일 에러) |

두 빌드 잡의 공통 셋업(mise → SPM 캐시 → `tuist install` → `tuist generate`)은
composite action `.github/actions/setup/action.yml` 한 곳에 있다.

로컬에서 같은 검사를 재현하려면 저장소 루트에서 다음을 돌린다.

```bash
mise exec -- swiftformat --lint .
mise exec -- swiftlint lint --quiet
Scripts/openapi-generate.sh --check
./.claude/scripts/xcbuild.sh test
mise exec -- tuist inspect dependencies
./.claude/scripts/xcbuild.sh build -configuration Release
```

- **의존성 검사**는 두 겹이다. `Tuist.swift` 의 `enforceExplicitDependencies` 는 `tuist generate` 시점에 빠진 의존을 막고,
  `tuist inspect dependencies` 는 CI 에서 import 하지만 명시하지 않은 의존(implicit)과 명시했지만 import 하지 않는
  의존(redundant)을 잡는다. 계정이 필요 없다. 실패하면 출력에 나온 타깃의 `dependencies`/`testDependencies` 를 고친다.
  피처의 구현·테스트가 자기 Interface 를 import 하지 않으면 `Project.feature` 의
  `implementationImportsInterface`·`testsImportInterface` 를 `false` 로 둔다.

- **유닛 테스트와 UI 테스트는 CI 에서 따로 돈다.** 유닛 테스트 → 시뮬레이터 끄기 → UI 테스트(`AllEndsUITests`) 순서다.
  한 번에 돌리면 러너에서 유닛 테스트 호스트 앱이 남아 UI 테스트의 첫 `launch()` 가 멈췄다. 로컬 `xcbuild.sh test` 는 한 번에 돈다.
- **테스트가 실패하면** 실행 요약 페이지의 Artifacts 에 `TestResults`(안에 `UnitTests.xcresult`, `UITests.xcresult`)가 올라간다(7일 보관).
  내려받아 Xcode 로 열면 실패 원인과 첨부를 볼 수 있다. 실패 시 상세 진단(sysdiagnose 비슷한 것)은 모으지 않는다.
  러너에서 10분씩 걸리기 때문이다. 테스트별 타임아웃(xcodebuild, 기본 10분)으로 끊긴 실패에도 멈춘 지점의
  스택(Spindump)은 번들에 남는다(로컬 실측). 스텝 타임아웃(유닛 30분, UI 15분)으로 끊기면 번들이 불완전할 수 있다.
  그 밖의 시뮬레이터 진단이 필요하면 로컬에서 재현한다.
  스냅샷 테스트가 깨졌으면 실제 렌더가 번들의 첨부로 들어가고, `SnapshotFailures` 아티팩트에도 PNG 로 올라간다.
- **커버리지**는 CI 유닛 테스트 스텝만 `-enableCodeCoverage YES` 로 모은다(로컬 `xcbuild.sh test` 는 그대로).
  `Scripts/coverage-summary.sh` 가 타깃별 라인 커버리지를 잡 요약(Summary)에 표로 붙인다. 게이트는 없다.
  대상은 워크스페이스 스킴의 `codeCoverageTargets`(앱과 모듈 구현 타깃)다.
- **컴파일 에러·경고**는 PR 파일 뷰에 인라인 주석으로도 달린다. **테스트 실패**는 실행 요약 페이지의
  Annotations 에만 보인다. Swift Testing 이 경로 없이 파일 이름만 내보내서 PR 의 파일에 붙지 않는다.
  (러너 이미지의 xcbeautify 를 쓴다. 이미지에 없거나 `--renderer` 를 모르는 버전이면 주석만 빠지고 잡은 그대로 돈다.)
- **러너**는 기본 `xcode-27`(Xcode 27 을 주는 유일한 GitHub 호스티드 러너, preview)이다.
  저장소 변수 `MACOS_RUNNER` 를 만들면 코드 수정 없이 다른 라벨(GA 라벨, 자체 호스팅 등)로 바꿀 수 있다.
- **Xcode 메이저를 올릴 때**는 `Tuist.swift` 의 `compatibleXcodeVersions` 와 `ci.yml` 의 기본 러너 라벨
  (또는 `MACOS_RUNNER`)을 함께 바꾼다. 둘이 어긋나면 `tuist generate` 가 멈춘다.
- **브랜치 보호**에서 `lint`, `build-test`, `release-build` 를 required status check 로 거는 것을 권장한다.
  워크플로를 지우거나 잡 이름을 바꾸기 전에는 이 설정을 먼저 풀어야 PR 이 막히지 않는다.
- 공개 저장소라 기본 러너 사용 시간은 과금되지 않는다(비공개로 바꾸면 macOS 는 분당 과금 배수가 크다).
  같은 PR 에 새 커밋이 오면 이전 실행은 취소된다. `main`·`develop` 푸시는 커밋마다 따로 돌아 연달아 머지해도 모든 커밋에 결과가 남는다.
- 외부 액션은 커밋 SHA 로 고정돼 있다(뒤에 버전 주석). Dependabot(`.github/dependabot.yml`)이 월 1회
  워크플로와 `.github/actions/*` 의 모든 액션을 PR 하나로 묶어 SHA 와 주석을 함께 올린다. 손으로 올릴 때도 둘을 함께 바꾼다.
- **템플릿 검증**: `.github/workflows/templates.yml` 이 `Tuist/**`, `Scripts/new-module.sh`, `mise.toml` 등이 바뀐 PR 에서만
  `Scripts/verify-templates.sh` 를 돌린다(스캐폴드가 쓰는 DesignSystem·Navigation API 가 바뀐 PR 포함). 작업 트리 사본에
  core·feature 모듈을 모든 옵션으로, 또 옵션 없이 만들어 포맷·린트, generate, 의존성 검사, 빌드, 새 모듈 테스트까지 한다.
  경로 필터 때문에 관련 없는 PR 에서는 잡이 생기지 않으므로 required check 로 걸지 않는다.
- **SPM·도구 업데이트**는 Renovate(`renovate.json`)가 맡는다. 매월 1일 새벽(서울 시간)에 `Tuist/Package.swift` 의
  패키지와 `mise.toml` 의 도구(tuist, swiftformat, swiftlint, OpenAPI 생성기)를 PR 하나로 묶어 올린다.
  firebase-ios-sdk 의 메이저 업데이트(13)는 따로 검토하기로 해서 막아 두었다. Actions 는 위 Dependabot 이 계속 맡는다.
  - 동작하려면 저장소 관리자가 [Renovate GitHub App](https://github.com/apps/renovate)을 이 저장소에 설치해야 한다.
    설치하면 온보딩 PR 과 Dependency Dashboard 이슈가 생긴다.
  - Renovate 가 `Tuist/Package.resolved` 를 갱신하지 않은 PR 이면, 그 브랜치에서 `tuist install --update` 를 돌려
    `Package.resolved` 를 커밋한다. 커밋하지 않으면 다른 기기와 CI 는 이전 버전을 계속 받는다.
  - tuist 버전이 오르면 `Tuist.swift` 의 `compatibleXcodeVersions` 와 CI 러너가 맞는지 PR 의 CI 로 확인한다.
- PR 본문은 `.github/pull_request_template.md` 가 기본값으로 채운다.

## 배포

`main` 에 머지하면 `.github/workflows/deploy.yml` 이 App Store 용으로 서명해 빌드하고 **TestFlight 에 올린다**.
심사 제출과 스토어 공개는 App Store Connect 에서 직접 한다.

**출시 순서**

1. `develop` 에서 `Configurations/Debug.xcconfig` 와 `Release.xcconfig` 의 `MARKETING_VERSION` 을 함께 올린다(PR → `develop`).
2. `develop` → `main` PR 을 올린다. 이미 출시한 버전(`v` 태그가 있는 버전)이면 `release-version` 검사가 실패한다.
3. "Create a merge commit" 으로 머지하면 빌드가 TestFlight 에 올라간다. 기기에서 확인한다.
4. App Store Connect 에서 그 빌드를 골라 심사에 낸다.
5. 스토어에 공개되면 그 빌드의 커밋에 `v1.1.0` 처럼 태그를 단다. 태그를 달아야 2번 검사가 그 버전을 막는다.

- 빌드 번호는 `<실행 번호>.<재시도 번호>`(예: `12.1`)로 자동으로 붙는다. xcconfig 의 `CURRENT_PROJECT_VERSION` 은 바꾸지 않는다.
- 심사에서 거절돼 고칠 때는 버전을 그대로 두고 다시 `main` 에 머지한다. 빌드 번호만 커진다.
- 올리기 전에 운영 푸시 권한, 유니버설 링크 권한, Firebase 설정이 들어 있는지 확인하고, 하나라도 없으면 멈춘다.

**설정** (저장소 Settings). 저장소 변수 `DEPLOY_ENABLED` 가 `true` 일 때만 돈다. 시크릿은 `main` 에서만 쓸 수 있는
환경 `app-store` 에 둔다. PR 에서는 읽을 수 없다.

| 시크릿 | 내용 |
| --- | --- |
| `DISTRIBUTION_CERTIFICATE_P12` | Apple Distribution 인증서와 개인 키(.p12)의 base64 |
| `DISTRIBUTION_CERTIFICATE_PASSWORD` | 위 .p12 를 내보낼 때 정한 비밀번호 |
| `APP_STORE_PROFILE` | `com.olivebridge.allends` 의 App Store 프로비저닝 프로파일(.mobileprovision)의 base64 |
| `FIREBASE_PLIST` | `App/Firebase/Release/GoogleService-Info.plist` 의 base64 |
| `APP_STORE_CONNECT_KEY_ID` · `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect API 팀 키의 키 ID 와 발급자 ID |
| `APP_STORE_CONNECT_KEY_P8` | 그 키의 .p8 파일 내용 그대로 |

인증서와 프로파일은 1년마다 만료된다. 새로 만들어 두 시크릿(과 비밀번호)을 바꾼다. 앱의 권한(entitlements)을 바꾸면
프로파일도 다시 받아 바꾼다.

## 모듈 추가

```bash
Scripts/new-module.sh feature Profile --demo
Scripts/new-module.sh core Payments --testing
mise exec -- tuist generate
```

형식은 `Scripts/new-module.sh <feature|core> <Name> [--demo] [--testing] [--resources]` 이다.
이름은 대문자로 시작하는 영숫자(UpperCamel)다.

| 옵션 | 만드는 것 | `Project.swift` |
| --- | --- | --- |
| `--demo` | `Demo/Sources/<Name>DemoApp.swift`, `Module.withDemoApp` 등록 | `hasDemoApp: true` |
| `--testing` | `Testing/Sources/` 의 픽스처(다른 모듈의 테스트·데모용) | `hasTestingSupport: true` |
| `--resources` | `Resources/Localizable.xcstrings` | `hasResources: true` |

직접 하는 일:

- 피처는 `App/Project.swift` 의 `dependencies` 에 `.module(.feature("Name"))` 와
  `.module(.featureInterface("Name"))` 를 추가하고, App 이 `<Name>Route` 를 화면으로 바꾸도록 연결한다.
- 새 Core 모듈은 `.core("Name")` 으로 참조한다(`.module(.core("Payments"))`). 기존 Core 모듈은 이름 있는 case 그대로다.
- 새 Core 모듈을 다른 모듈이 쓰거나, 이 모듈(테스트·데모 포함)이 다른 모듈을 쓰면
  `Module.swift` 의 `mayDepend(on:)` 에 `(.feature, .core("Payments"))`, `(.core("Payments"), .domain)` 같은 규칙을 더한다.
  없으면 generate 가 문구 없이 멈춘다. App 은 규칙 없이 의존할 수 있다.
- 모듈이 늘었으니 `Scripts/module-graph.sh` 로 의존 그래프를 다시 만든다.
- `Project+Templates.swift` 나 DesignSystem API 를 바꾸면 템플릿(`Tuist/Templates/`)이 따라가지 못할 수 있다.
  `Scripts/verify-templates.sh` 가 작업 트리 사본에서 모든 옵션으로 모듈을 만들어 generate·inspect·빌드·테스트까지 해 본다
  (원본은 건드리지 않는다). CI 도 `Tuist/**` 등이 바뀐 PR 에서 같은 검사를 돈다.

스크립트가 하는 일(손으로 할 때도 같다):

1. `Tuist/Templates/<feature|core>` 템플릿으로 `Modules/Features/<Name>/` 또는 `Modules/Core/<Name>/` 에
   `Project.swift`(`Project.feature(...)` / `Project.core(...)`)와 샘플 소스·테스트를 만든다.
   이미 같은 이름의 폴더나 등록이 있으면 아무것도 바꾸지 않고 멈춘다.
2. `Module.swift` 의 `Module.all` 에 등록한다. 데모 앱을 켜면 `Module.withDemoApp` 에도 넣는다.
   두 목록 끝의 마커 주석 바로 위에 넣으므로 마커를 지우거나 옮기지 않는다.
   워크스페이스 스킴이 이 목록으로 빌드·테스트 대상을 정하므로, 빠지거나 어긋나면 `tuist generate` 가 멈춘다.
3. 옵션을 켠 폴더만 남긴다. 템플릿이 기대하는 폴더는 다음과 같다.

   | 폴더 | 언제 |
   | --- | --- |
   | `Sources/`, `Tests/` | 항상 |
   | `Interface/Sources/` | feature |
   | `Resources/` | `hasResources: true` |
   | `Testing/Sources/` | `hasTestingSupport: true` |
   | `Demo/Sources/` (`@main` 포함) | `hasDemoApp: true` |
   | `README.md` 등 `*.md`, `docs/` | 선택. 있으면 빌드와 무관하게 Xcode 탐색기에 자동으로 보인다 |

만든 뒤 import 를 늘리면 `enforceExplicitDependencies` 때문에 그 모듈을 해당 타깃의
`*Dependencies` 에 모두 적어야 한다. 빠지면 `tuist generate` 가 실패한다.
자기 `<Name>Testing` 은 자동으로 연결하지 않는다. 자기 테스트·데모가 그 픽스처를 import 하게 되면
`testDependencies`/`demoDependencies` 에 `.testing(.core("Name"))`(피처는 `.testing(.feature("Name"))`)를 적는다.
import 하지 않는 모듈을 적으면 `tuist inspect dependencies` 가 중복 의존으로 잡는다.

## 템플릿에서 가져온 것

이 저장소는 Tuist 모듈화 템플릿을 `Scripts/rename.sh AllEnds com.olivebridge "Olive Bridge"` 로 바꿔 시작했다.
템플릿 시절의 샘플(Home 피처, Item 도메인, 토큰 인증)은 지웠다. 모듈 README 의 코드 예시 일부는 사용법을 보여 주는 예시이고,
실제 타입은 기능을 만들며 생긴다.

## 코드 스타일

- 포맷은 swiftformat(`.swiftformat`), 린트는 SwiftLint(`.swiftlint.yml`)가 기준이다.
  둘이 겹치는 규칙(trailing comma, 수식어 순서)은 swiftformat 이 맡는다.
- 저장소는 항상 `swiftformat .` 을 돌린 상태를 유지한다. 규칙을 바꾸면 전체를 다시 포맷해서 별도 커밋으로 남긴다.

## 문제 해결

**`tuist generate` 가 실패한다** — `enforceExplicitDependencies` 가 켜져 있다.
import 하는 모듈이 해당 타깃의 `*Dependencies` 에 빠져 있으면 생성 단계에서 막는다.
에러 메시지가 어느 타깃의 어느 의존성인지 알려준다.

**Xcode 에서 정의 이동이 안 된다** — `buildServer.json` 이 없거나 낡았다.
위 "처음 실행" 의 `xcode-build-server config` 를 다시 실행한 뒤 한 번 빌드한다.

**앱은 빌드되는데 데모 타깃이 깨져 있다** — `AllEnds` 스킴은 앱과 그 의존성만 빌드해서
피처 데모(`TodayDemo` 등) · `DesignSystemDemo` 의 컴파일 에러를 놓친다. `AllEnds-Workspace` 는 데모까지
포함하므로, 커밋 전 검증은 이 스킴으로 한다(`.claude/scripts/xcbuild.sh` 가 쓰는 스킴이다).

Claude Code 쪽 문제(훅이 안 돈다, LSP 가 붙지 않는다 등)는
[.claude/README.md](.claude/README.md) 의 "문제 해결" 을 본다.
