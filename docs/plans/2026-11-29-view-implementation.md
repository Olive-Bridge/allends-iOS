# 뷰 구현 (기능 없이 화면만)

## 목표

- 앱을 실행하면 기본 탭인 **오늘** 탭에 오늘의 나라 화면(10개 항목 + 하단 고정 기도 버튼)이 샘플 데이터로 보인다.
- 세계, 나의 기도, 설정 탭과 국가 상세, 기도한 나라(자세히), 언어 선택, 미전도 기준 안내 시트가
  Claude 디자인 시안과 같은 구성과 색으로 보인다. 라이트와 다크 모두 확인한다.
- 화면 사이 이동이 동작한다.
  - 세계 목록 → 국가 상세
  - 나의 기도 '자세히' → 기도한 나라
  - 기도한 나라의 행 → 국가 상세
  - i 버튼 → 미전도 기준 시트
  - 설정 '앱 언어' → 언어 선택
- 기도 버튼, 핀, 정렬, 대륙 탭, 검색어, 화면 모드, 알림 토글 같은 상태는 화면 안의 `@State` 로만 바뀐다.
  저장되지 않는다.
- `./.claude/scripts/xcbuild.sh build` 와 `test` 가 통과한다.

## 범위 밖

- 서버 API 호출, 캐시, 기도 기록 저장(SwiftData 등), 연속 기록 계산, 알림 예약(UNUserNotificationCenter).
- 실제 사진과 지도 이미지 로딩. 이번에는 자리표시만 둔다. 지도는 두 장을 겹쳐 색을 입히는 뷰 구조까지만 만든다.
- 화면 모드와 언어를 실제로 적용하는 것. 설정 화면의 선택 표시만 바뀐다.
- 오류 신고 메일 작성, App Store 열기, 업데이트 권장과 강제 업데이트 화면, 공지.
- 7개 언어 번역. 한국어 키만 넣는다.
- ViewModel. 기능 단계에서 `@Observable` ViewModel 로 옮긴다. 지금은 뷰가 Domain 모델을 생성자로 받는다.
- `docs/deferred-fixes.md` 의 기존 항목. 아래 "위험 요소"에서 관련 항목만 짚는다.

## 전제

구현 세션은 이 문서만 읽는다.

### 시각 기준: Claude 디자인 "AllEnds 디자인"

- 주소: `https://claude.ai/artifact/Uas5sXrrA9XKBpEvPswkZ6`. Artifact 도구 `read` 로 `project/<이름>.dc.html` 을 읽는다.
- 대지(390pt 폭) 목록:

  | 화면 | 라이트 | 다크 |
  | --- | --- | --- |
  | 오늘의 나라 | `Main` | `D_Main` |
  | 세계 탭 | `World` | `D_World` |
  | 나의 기도 탭 | `MyPrayer` | `D_MyPrayer` |
  | 기도한 나라 | `PrayerRecords` | `D_PrayerRecords` |
  | 설정 탭 | `Settings` | `D_Settings` |
  | 미전도 기준 안내 | `Definition` | `D_Definition` |
  | 종교 비율 표시 규칙 | `Religion` | 없음 |

- 캔버스 메모: 수치는 Joshua Project 참고값이고, `[ ]` 는 API 가 채울 자리다. 사진은 Unsplash 에서 고를 자리다.
  하단 기도 버튼과 탭 바는 화면에 고정된다.
- 디자인 값 요약. 라이트 기준이고 다크 값은 `D_*` 대지를 본다.
  - **배경과 표면:** 배경 `#FBF6EF`, 카드 흰색(모서리 18), 목록 카드 모서리 14, 구분선 `#F1EAE0`.
  - **글자:** 본문 `#2A2D3A`, 보조 `#74706A`.
  - **강조:** 강조색 `#566FB3`. 세계 현황 카드와 연속 기록 카드는 강조색 바탕에 흰 글자, 보조 글자 `#E0E6F5`.
  - **오늘의 나라:**
    - 사진 220pt(16:9 자리), 좌상단에 "오늘의 나라 · 11월 27일" 캡슐.
    - 국기 + 국가명(Noto Serif 28 Bold), 그 아래 "동아시아 · 아시아"(13pt 보조).
    - 정보 카드 1단: 지도 141×94(3:2, 모서리 10, 바다색 위에 땅색 마스크 + 강조색 마스크), 오른쪽에 인구와 주요 종교(18 Bold, 라벨 11).
    - 정보 카드 2단: 종교 비율. 14pt 막대에 칸 사이 2pt, 최소 3pt. 그 아래 2열 범례.
    - 정보 카드 3단: 미전도 현황과 i 버튼. 2열이고, 26 Bold 강조색으로 % 를 쓰고 12pt 로 부분 / 전체를 쓴다.
    - "나라 상황"(Serif 21): 굵은 소제목 15 + 본문 15, 행간 1.7.
    - "기도제목"(Serif 21): 흰 카드에 번호 원(24pt, `prayerNumberBackground`/`prayerNumber`).
    - 출처(11pt) → 하단 고정 버튼(높이 54, 모서리 14).
      - 기도 전: 강조 바탕에 "<나라>을 위해 기도했어요".
      - 기도 후: 흰 바탕에 강조 테두리 1.5와 체크 아이콘 + "기도했어요".
  - **세계 탭:**
    - 큰 제목 "세계"(Serif 30).
    - 세계 현황 카드: 2×2 수치(미전도 인구, 미전도 종족, 사역 자원이 없는 언어, 세계 기독교인 비율), "Joshua Project 기준"과 i 버튼.
    - 검색 필드(높이 46, 모서리 12). 대륙 탭 3×2(높이 36 캡슐): 전체 197, 아시아 48, 아프리카 54, 유럽 46, 아메리카 35, 오세아니아 14.
    - 목록 제목: "전체 197개국".
    - '고정한 나라' 카드: 행 배경 `#F1F4FB`(= `accentSubtle` 계열), 채운 핀.
    - 초성별 둥근 카드(국기 24, 이름 15 Medium, 빈 핀 44pt 버튼).
    - 오른쪽 초성 색인(24pt 폭). 해당 초성이 있으면 강조색, 없으면 흐린 색.
    - 결과가 없으면 "검색 결과가 없어요".
    - 하단 "Data provided by Joshua Project · 대륙 구분: 유엔 M49".
  - **나의 기도 탭:**
    - 큰 제목.
    - 연속 기록 카드: "하루도 빠짐없이", "7일째 기도하고 있어요", 최근 7일 원과 오늘 표시.
    - 2열 카드: 기도한 날, 총 기도 횟수.
    - 기도한 나라 카드: "자세히 >", 11.7% · 23 / 197개국, 8pt 진행 막대.
    - 기도 알림 섹션: 토글, 시간 행과 삭제 버튼(빨간 마이너스), "+ 알림 시간 추가". 3개면 비활성이 되고 문구가 "(최대 3개)"로 바뀐다.
    - 안내 문구, "기도 기록은 이 기기에만 저장됩니다."
  - **기도한 나라:**
    - 뒤로 + 제목, 요약(11.7% · 23 / 197개국).
    - 정렬 세그먼트 **최신순 / 횟수순**.
    - 행: 국기, 이름, "마지막 기도 11월 27일", 오른쪽 "6번".
  - **설정 탭:**
    - 화면 모드 3분할 세그먼트(시스템/라이트/다크, 바탕 `#EFE8DD`).
    - 언어 행 "앱 언어 · 한국어 >"와 7개 언어 안내 문구.
    - 지원 섹션: 오류 신고와 설명, 메일 안내 문구.
    - 정보 섹션: 앱 버전(현재·최신 + "업데이트" 캡슐), 데이터 출처 Joshua Project, 사진 크레딧 Unsplash 작가, 지도 Made with Natural Earth.
    - 하단 "Olive Bridge".
  - **미전도 기준 시트:**
    - 제목 "미전도 종족이란?"과 한 줄 정의.
    - 두 조건 박스: 기독교인 5% 이하, 복음주의자 2% 이하.
    - 용어 풀이 2개, 두 숫자 읽는 법 3줄, "기준: Joshua Project" 링크, "확인" 버튼.
  - **종교 색(라이트 / 다크):**

    | 종교 | 라이트 | 다크 |
    | --- | --- | --- |
    | 기독교 | `#566FB3` | `#A7B4DA` |
    | 무종교 | `#BDB5AA` | `#827D75` |
    | 불교 | `#EAC27D` | `#D9B06A` |
    | 기타 | `#CDBFE3` | `#9F92BD` |
    | 이슬람 | `#7FB2A4` | 시안 없음 |
    | 힌두교 | `#E39C7B` | 시안 없음 |
    | 민족 종교 | `#B99B86` | 시안 없음 |
    | 미상 | `#E6DED2` | 시안 없음 |

  - **종교 비율 표시 규칙** (기획서 + `Religion` 대지):
    - 기독교 + 기독교 외 가장 큰 종교 2개 + 기타로, 최대 4칸만 보인다.
    - 기독교는 항상 맨 앞이고 0% 여도 보인다. 큰 종교 2개는 비율 순, 기타는 맨 뒤다.
    - 기타 = 나머지 종교 합 + 기타·미상. 기타·미상은 큰 종교 2개를 고를 때 빠진다.
    - 주요 종교 = 묶기 전 가장 큰 종교.
    - 1% 미만은 소수 첫째 자리까지 쓴다.
- **시안과 기획서가 다른 곳:**
  - `PrayerRecords.dc.html` 안에 두 버전이 섞여 있다. 하나는 최신순/횟수순이고, 다른 하나는 대륙별/횟수순인데 스크립트만 남아 있고 마크업과 연결되지 않는다.
    **기획서(95행)를 따라 최신순 / 횟수순으로 한다.**
- **시안에 없는 화면:**
  - 언어 선택: 기본 리스트에 체크 표시로 만든다.
  - 국가 상세의 핀 버튼: 툴바 오른쪽에 둔다.

### 기획서

- 원본: `/Users/kimhakdo/Desktop/AllEnds/Docs/기획서.md`.
- 오늘의 나라 10개 항목: 31~50행.
- 하단 기도 버튼: 53행. 국가 상세에도 같은 버튼이 있다.
- 핀 고정: 66~73행.
  - 고정하는 법: 옆으로 밀기, 길게 누르기 메뉴, 국가 상세 상단 핀 버튼.
  - 각 탭 목록 맨 위에 '고정한 나라' 카드를 두고, 고정한 나라가 없으면 숨긴다.
  - 고정한 순서대로 보이고, 끌어서 순서를 바꾼다.
  - 검색 중에는 선택한 탭 안에서 걸러지고, 고정한 나라가 위에 온다.
- 기도한 나라: 95행. 설정: 116~119행.
- 지도 이미지 (39·252·345·350행):
  - CDN 의 `maps/{ISO2}_base@2x.png` 등 4장이다. 배경과 강조 레이어 각각 2x·3x 이고, 알파 마스크다.
  - 배경 위에 강조를 겹치고 템플릿 이미지로 색을 입힌다.
  - 작은 나라 27개국은 강조 레이어에 위치 표시 원이 들어 있다.
  - 색: 땅 `mapLand`, 바다 `mapSea`, 강조는 `accent`.
- **MapKit 은 쓰지 않는다.**

### 저장소 현황 (worktree 기준 경로)

- **피처 루트 화면:** 모두 자리표시다.
  - `Modules/Features/Today/Sources/TodayView.swift:11`
  - `Modules/Features/World/Sources/WorldView.swift:11`
  - `Modules/Features/World/Sources/CountryDetailView.swift:11` (`init(iso2:)`)
  - `Modules/Features/MyPrayer/Sources/MyPrayerView.swift:11`
  - `Modules/Features/Settings/Sources/SettingsView.swift:11`
- **Route:**
  - `TodayRoute`, `MyPrayerRoute`, `SettingsRoute` 는 `case main` 하나뿐이다.
    피처 테스트 `*Tests.swift:14` 가 `#expect(XRoute.main == .main)` 로 고정한다.
  - `WorldRoute.country(iso2:)` 는 딥링크 `allends://world/countries/KR` 가 쓴다(`WorldRoute+PathComponents.swift`). 시그니처를 유지한다.
- **App 연결:**
  - `App/Sources/DI/AppContainer+{Today,World,MyPrayer,Settings}.swift` 의 `makeXxxView()` 와 `makeView(for: XxxRoute)` 가 화면을 만든다.
  - `App/Sources/DI/AppContainer+Navigation.swift` 의 `makeView(for: AppRoute, router _: any Routing)` 는 지금 router 를 버린다.
  - `App/Sources/Navigation/TabRootView.swift` 가 탭별 `NavigationStack(path:)` 의 루트를 만든다. `router.router(for: tab)` 로 탭의 `ScopedRouter` 를 얻는다.
  - `View+AppDestinations.swift` 는 `navigationDestination(for: AppRoute.self)` 를 한 곳에만 등록한다.
  - `AppRoute.init?(_ route:)` (`App/Sources/Navigation/AppRoute.swift`) 가 피처 Route 를 런타임 캐스팅으로 감싼다. 새 Route **타입**을 만들 때만 고치고, case 를 더할 때는 고칠 필요가 없다.
- **기본 탭:** `AppRouter.selectedTab = .today` (`App/Sources/Navigation/AppRouter.swift:20`) 로 이미 오늘 탭이다. `RootView` 가 `TabView` + `.tabItem(Label(tab.title, icon: tab.icon))` 를 쓴다. 바꾸지 않는다.
- **라우팅 API:** `Navigation` 모듈의 `Routing` 프로토콜은 `push`, `pop`, `popToRoot`, `present(_:style:)`, `dismiss` 를 갖는다. 피처 데모 앱은 `Navigation.Router` 를 쓴다.
- **DesignSystem** (`Modules/Core/DesignSystem/Sources`):
  - 토큰: `ColorTokens`, `TypographyTokens`, `SpacingTokens`.
    - `ColorTokens` 에는 `accent`, `accentFill`, `accentSubtle`, `onAccent`, `onAccentSecondary`, `surface`, `separator`, `prayerNumber`, `prayerNumberBackground`, `mapLand`, `mapSea` 가 있다.
    - 팔레트 원색은 `ColorTokens.swift:22~70`.
    - 타이포는 display, titleLarge/Medium/Small, bodyLarge/Medium/Small, label, caption. 제목 서체는 `AppFontProvider(serifScript:)`.
  - 컴포넌트: `AppListRow`, `AppSectionHeader`, `AppChevron`, `AppRowDetail`, `AppDivider`, `AppBadge`, `AppChip`, `AppSearchField(placeholder:text:onSubmit:)`, `AppTextField`, `AppFittedSheet`, `AppBottomSheet`, `AppStatusView`, `AppSkeleton`, `AsyncButton`, `AppIcon`(SF Symbol 래퍼).
  - 스타일: `Primary/Secondary/TextButtonStyle`, `AppPressableStyle`, `AppSwitchToggleStyle`, `AppLinearProgressViewStyle`.
  - 미리보기: `.appPreview()`. 사용법은 `Modules/Core/DesignSystem/docs/CHEATSHEET.md`.
- **Domain:** `Modules/Core/Domain/Sources/AppLanguage.swift` 하나뿐이다. 매니페스트는 `Project.core(name: "Domain")` 로 의존성이 없다.
- **모듈 규칙** (`Tuist/ProjectDescriptionHelpers/Module.swift`):
  - 새 모듈은 `Module.all` 에 등록한다(155행 위). 데모 앱이 있으면 `withDemoApp` 에도 등록한다.
  - `mayDepend(on:)` 은 나열하지 않은 조합을 모두 금지한다. 지금 feature 는 featureInterface, domain, designSystem, navigation, tracking, featureFlags 에만 의존할 수 있다.
    **core 모듈끼리(예: 새 모듈 → DesignSystem)는 아직 규칙이 없다.**
  - 위반하면 generate 가 멈추지만 Tuist 가 stderr 를 버린다. 문구를 보려면 오류에 찍힌 `xcrun swift ... Project.swift --tuist-dump` 명령을 직접 실행한다.
  - 모듈 생성 스크립트: `Scripts/new-module.sh <feature|core> <Name> [--demo] [--testing] [--resources]`.
- **문구:**
  - `String(localized: "한국어 원문", bundle: .module)` 로 쓰고, 키는 한국어 원문이다. 피처마다 `Resources/Localizable.xcstrings` 가 있다.
  - 문구를 더하면 `Scripts/font-subset.sh` 를 다시 돌린다. 서브셋은 7개 언어의 197개국 이름 + 모든 `*.xcstrings` 문구 + 언어 이름을 담는다.
  - 따라서 국가명과 xcstrings 문구에는 제목 서체를 써도 안전하다. **샘플 본문(xcstrings 밖)에는 제목 서체를 쓰지 않는다.**
- **기존 테스트가 거는 조건:**
  - DesignSystem `DesignTokenTests`: 대비 4.5:1, `Diagnostics/ColorTokenContrastPairs.swift`.
  - DesignSystem `ComponentSnapshotTests`.
  - App `AppRouteTests`, `AppRouterTests`, `DeepLinkParserTests`.
- **규약** (`.claude/rules/swift.md`):
  - 강제 언래핑 금지. 리터럴 문자열은 `String(localized:)`. UI 수치는 파일 하단 `private enum Layout`.
  - 타입당 한 파일. UI 타입은 `@MainActor`. 싱글턴 금지. 파일·블록 단위 swiftlint 억제 금지.
  - 테스트는 Swift Testing, 이름은 `동작_조건_기대결과`.

### 플랫폼 (iOS 17.0, Swift 6.0, 새 외부 의존성 없음)

- 모두 iOS 17 이하에서 쓸 수 있어 대체 코드가 필요 없다.
  - `NavigationStack` / `navigationDestination` (16)
  - `@Observable` (17)
  - `#Preview` + `@Previewable` (17)
  - `ContentUnavailableView` (17)
  - `contentMargins` (17), `listSectionSpacing` (17)
  - `swipeActions`, `contextMenu`
  - `ScrollViewReader`
  - `AsyncImage` (15)
  - `Image.renderingMode(.template)`
- `Tab`(iOS 18)과 `MapSelection`(18)은 쓰지 않는다.
- `.tabItem` 은 SDK 문서상 27.3 에서 deprecated 다. 최소 17 에서 경고가 나는지는 구현 중 확인한다. 이미 쓰고 있는 코드라 이번에 바꾸지 않는다.
- 국가명: `Locale.current.localizedString(forRegionCode: iso2)`.
- 국기: ISO2 의 각 글자를 Regional Indicator(`0x1F1E6 + (글자 - "A")`)로 바꾼다.
- zh-Hans/zh-Hant 글리프 구분은 `typesettingLanguage(_:)` (17) 로 한다. 이번 범위 밖이고, deferred-fixes (3) 과 함께 처리한다.
- 모듈 번들 문구는 `bundle: .module` 을 빠뜨리면 키가 그대로 보인다.

## 결정 사항

| 결정 | 선택 | 이유 |
| --- | --- | --- |
| 10개 항목 공유 화면 위치 | 새 core 모듈 `CountryProfile`(`Modules/Core/CountryProfile`). DesignSystem, Domain 에 의존하고 Today, World 가 import 한다 | 사용자 결정. 피처끼리는 의존할 수 없다. DesignSystem 에 도메인 화면을 섞지 않는다 |
| 화면 데이터 | Domain 에 순수 struct 엔티티를 두고, 샘플은 Domain 의 `*+Sample.swift` 에 `static let sample` 로 둔다 | 사용자 결정. 기능 단계에서 서버 매핑이 같은 타입을 채운다 |
| 샘플을 DEBUG 로 가릴지 | **가리지 않는다.** Release 에도 컴파일된다. 기능 단계에서 지운다 | App 이 샘플을 넘기므로 DEBUG 로 가리면 Release 빌드가 깨진다. 아직 출시 전이다. `docs/deferred-fixes.md` 에 "샘플 제거" 항목을 남긴다 |
| 샘플 본문의 문자열 리터럴 | 샘플 파일 안의 국가 본문과 수치는 리터럴로 둔다(xcstrings 에 넣지 않는다) | 서버가 줄 데이터의 대역이라 UI 문구가 아니다. 카탈로그와 서체 서브셋을 더럽히지 않는다. 규약 예외로 이 문서에 기록한다 |
| ViewModel | 이번에는 만들지 않는다. 뷰는 Domain 모델을 생성자로 받고, 상호작용 상태는 `@State` 로만 둔다 | 기능 범위 밖. 기능 단계에서 `@MainActor @Observable` ViewModel 로 옮긴다 |
| 화면 이동 | 연결한다. 피처 루트와 상세 뷰가 `router: any Routing` 을 받고, App 이 `ScopedRouter` 를 넘긴다 | 사용자 결정 |
| 새 Route | `MyPrayerRoute.prayedCountries`, `SettingsRoute.language` 를 더한다. 기존 `.main` 은 남긴다 | `.main` 을 지우면 테스트, AppContainer switch, 데모가 한꺼번에 깨진다. 정리는 따로 한다 |
| 미전도 기준 시트 | Route 를 만들지 않고, `CountryProfile` 안에서 `.sheet(isPresented:)` + `AppFittedSheet` 로 띄운다. 세계 현황 카드의 i 버튼도 같은 뷰를 쓴다 | 오늘, 국가 상세, 세계 세 곳에서 열리고 딥링크가 필요 없다. 탭을 넘나드는 Route 를 만들지 않아도 된다 |
| 기도한 나라 → 국가 상세 | MyPrayer 가 `WorldInterface` 에 의존해 `router.push(WorldRoute.country(iso2:))` 를 부른다 | feature → featureInterface 는 허용되어 있다 |
| 기도한 나라 정렬 | 최신순 / 횟수순 | 기획서 95행이 기준이다. 시안의 대륙별 버전은 연결되지 않은 잔재다 |
| 탭 바 | 기존 시스템 `TabView` + `.tabItem` 을 유지한다 | 이미 구현되어 있고 iOS 17 에서 쓸 수 있다. 시안의 탭 바는 시스템 탭 바를 그린 것이다 |
| 세계 검색 | 콘텐츠 안의 `AppSearchField`(시안 위치) | 플랫폼 조사는 `.searchable` 을 권했지만, 시안은 세계 현황 카드 아래에 검색 필드를 둔다. **충돌 → 시안을 따른다** |
| 세계 목록 컨테이너 | `List` + 섹션. `scrollContentBackground(.hidden)`, `listRowBackground`, `contentMargins` 로 시안의 둥근 카드에 맞춘다. 초성 색인은 오른쪽 오버레이 + `ScrollViewReader.scrollTo(섹션 id)` | 기획서가 요구하는 옆으로 밀기(`swipeActions`)와 끌어서 순서 바꾸기(`onMove`)는 `List` 에서만 기본으로 된다. ScrollView 로 하면 직접 구현해야 한다 |
| 초성 색인 | 한국어는 초성(ㄲ→ㄱ 같은 쌍자음 합침) 14개. 다른 언어는 첫 글자 대문자(diacritic 제거)로 한다. 순수 함수 `IndexKey` 를 World 에 두고 테스트한다 | 시안의 규칙을 그대로 옮긴다. 다른 언어 색인 모양은 번역 단계에서 다시 본다 |
| 지도 뷰 | `CountryMapView(baseURL:highlightURL:)`: 바다색 바탕 위에 `AsyncImage` 두 장을 `.renderingMode(.template)` 로 겹치고 `mapLand`, `accent` 로 칠한다. URL 이 nil 이면 바다색 바탕만 보인다 | 기획서 350행. 샘플 URL 은 nil 로 둔다 |
| 사진 | `CountryHeroImage(url:)`: 16:9, URL 이 nil 이면 자리표시(`surfaceMuted` 바탕 + `AppIcon.photo`)를 보인다 | 실제 로딩은 범위 밖 |
| 종교 색 | `ColorTokens` 에 `religionChristianity` 등 8개를 더한다. 라이트와 다크는 시안 값을 쓴다. Domain 의 `Religion` 과 색을 잇는 매핑은 `CountryProfile` 에 둔다 | DesignSystem 은 Domain 을 모른다. 시안에 다크 값이 없는 4개는 아래 "위험 요소" 참조 |
| 종교 비율 묶기 | Domain 에 `ReligionBreakdown`(순수 함수)을 두고 테스트한다 | 기획서의 표시 규칙이다. 서버가 이미 묶어서 주는지는 구현 중 확인(`Networking/Sources/Generated` 스키마). 서버가 묶어서 주면 이 단계는 표시 모델만 남긴다 |
| 번역 | 한국어 키만 넣는다. `font-subset.sh` 는 마지막 단계에서 한 번 돌린다 | 사용자 결정 |
| 국가 상세 데이터 | `CountryDetailView(iso2:router:)` 는 샘플 목록에서 iso2 로 찾고, 없으면 대한민국 샘플에 그 iso2 를 바꿔 넣은 값을 쓴다 | 딥링크로 어떤 iso2 가 와도 화면이 뜨게 한다. 기능 단계에서 서버 조회로 바뀐다 |

## 변경 계획

각 단계는 독립적으로 빌드가 통과해야 하고, 커밋 하나 분량이다.
검증의 기본은 `./.claude/scripts/xcbuild.sh build` 이고, 단계별 추가 검증을 적는다.
화면 확인은 run 스킬이나 iOS 시뮬레이터 도구로 한다. UDID 는 `./.claude/scripts/xcbuild.sh udid` 로 얻는다.

### 1. Domain 엔티티와 샘플

- **파일:** `Modules/Core/Domain/Sources/` 아래, 타입당 한 파일.
  - `Continent.swift`: M49 5개 대륙(`asia, africa, europe, americas, oceania`). 표시 문구는 피처가 맡는다.
  - `Religion.swift`: `christianity, islam, buddhism, hinduism, ethnic, nonReligious, other, unknown`.
  - `ReligionShare.swift`: `religion`, `percent: Double`.
  - `ReligionBreakdown.swift`:
    - `init(shares:)` 가 기획서 규칙대로 최대 4칸 `segments: [ReligionShare]` 와 `primary: Religion` 을 만든다.
    - 테스트할 분기는 아래 "테스트 전략" 참조.
  - `UnreachedStat.swift`: `percent`, `part`, `total`. 인구와 종족이 같이 쓴다.
  - `CountrySituation.swift`: 소제목 + 본문 문단 배열.
  - `CountryDetail.swift`:
    - `iso2`, `regionName`(예: "동아시아"), `continent`, `population`, `religions: [ReligionShare]`, `unreachedPopulation`, `unreachedPeoples`, `situations`, `prayerTopics: [String]`, `sources: String`, `writtenAt: Date`, `photoURL: URL?`, `mapBaseURL: URL?`, `mapHighlightURL: URL?`.
    - 국가명은 저장하지 않고 iso2 에서 만든다.
  - `CountrySummary.swift`: 목록 행 `iso2`, `continent`.
  - `WorldSummary.swift`: 미전도 인구, 미전도 종족, 사역 자원이 없는 언어(`UnreachedStat`), 세계 기독교인 비율.
  - `PrayerSummary.swift`: `streakDays`, `recentDays: [Bool]`(7칸, 마지막이 오늘), `totalDays`, `totalCount`, `prayedCountryCount`, `allCountryCount`.
  - `PrayedCountry.swift`: `iso2`, `count`, `lastPrayedAt: Date`.
  - `CountryFlag.swift`: `static func emoji(iso2:) -> String?`. 대문자 A~Z 두 글자가 아니면 nil 이다.
  - `CountryDetail+Sample.swift`, `CountrySummary+Sample.swift`, `WorldSummary+Sample.swift`, `PrayerSummary+Sample.swift`, `PrayedCountry+Sample.swift`:
    - 대한민국 본문과 수치는 `Main.dc.html` 의 값을 쓴다.
    - 목록 34개국은 `World.dc.html` 의 `raw` 배열이다.
    - 기도 기록 8개국은 `PrayerRecords.dc.html` 의 값이다.
    - 세계 현황은 시안이 `[API]` 이므로 자리표시 수치를 넣고 주석으로 표시한다.
- **변경:** 모두 `public`, `Sendable`, `Hashable` 로 둔다. `Date` 를 쓰는 샘플은 고정 날짜(`DateComponents`)로 만든다. 시계에 의존하지 않는다.
- **검증:** build. 2단계의 테스트를 이 커밋에 같이 넣는다.

### 2. Domain 테스트

- **파일:** `Modules/Core/Domain/Tests/ReligionBreakdownTests.swift`, `CountryFlagTests.swift`.
  기존 `Tests` 폴더 구성은 구현 중 확인한다.
- **변경:** 아래 "테스트 전략"의 케이스.
- **검증:** `./.claude/scripts/xcbuild.sh test -only-testing:DomainTests` (타깃 이름은 구현 중 확인).

### 3. DesignSystem 종교 색 토큰

- **파일:** `Modules/Core/DesignSystem/Sources/Tokens/ColorTokens.swift`.
  필요하면 `Diagnostics/ColorTokenContrastPairs.swift` 와 DesignSystem `Demo/Catalog` 도 고친다.
- **변경:**
  - 팔레트에 종교 원색을 더하고, `ColorTokens` 에 `religionChristianity`, `religionIslam`, `religionBuddhism`, `religionHinduism`, `religionEthnic`, `religionNonReligious`, `religionOther`, `religionUnknown` 을 더한다.
  - 라이트와 다크 팔레트 생성부(`public extension ColorTokens`, 242행 이후)에 값을 넣는다.
  - 다크 값이 없는 4개(이슬람, 힌두교, 민족 종교, 미상)는 기존 4개의 명도 변화량에 맞춘 값을 임시로 넣는다. 사용자에게 시안 추가를 요청한다(위험 요소).
  - 막대 칸은 글자가 아니므로 대비 쌍에는 넣지 않는다.
- **검증:** build, `test -only-testing:DesignSystemTests`. 대비 테스트와 스냅숏 테스트가 깨지지 않는지 본다.

### 4. CountryProfile 모듈 생성과 의존 규칙

- **파일:**
  - `Scripts/new-module.sh core CountryProfile --resources` 를 실행한다. 데모 앱은 만들지 않고 미리보기로 확인한다.
  - 스크립트가 만든 `Modules/Core/CountryProfile/Project.swift`.
  - `Tuist/ProjectDescriptionHelpers/Module.swift`.
  - `Modules/Features/Today/Project.swift`, `Modules/Features/World/Project.swift`.
- **변경:**
  - `Module.swift`:
    - `Module.all` 에 `.core("CountryProfile")` 를 등록한다. 스크립트가 하는지 확인한다.
    - `mayDepend(on:)` 에 `(.core("CountryProfile"), .designSystem)`, `(.core("CountryProfile"), .domain)`, `(.feature, .core("CountryProfile"))` 를 더한다.
    - `.core` 는 associated value 가 있어 패턴으로 쓰기 어렵다. 이름 비교 분기로 할지, `Module` 에 `case countryProfile` 를 정식으로 둘지는 구현 중 확인한다. 정식 case 를 권장한다(`.domain` 등과 같은 방식).
  - `Project.swift` (CountryProfile): `dependencies: [.module(.designSystem), .module(.domain)]`, `hasResources: true`, `isMainActorByDefault` 는 다른 UI 모듈 설정을 따른다(DesignSystem 매니페스트 확인).
  - Today, World 매니페스트 `dependencies` 에 `.module(.countryProfile)` 과 `.module(.domain)` 을 더하고, `demoDependencies` 에도 같이 더한다.
  - 빈 자리표시 소스 하나를 둬서 타깃이 비지 않게 한다.
- **검증:**
  - generate + build. 생성이 실패하면 Tuist 오류의 `--tuist-dump` 명령으로 문구를 확인한다.
  - `Scripts/module-graph.sh` 로 그래프에 순환이 없는지 본다.

### 5. CountryProfile 화면 구성요소

- **파일:** `Modules/Core/CountryProfile/Sources/` 아래, 타입당 한 파일. 모두 `public` 이 필요한 것만 연다.
  - `CountryProfileView.swift` (public):
    - `init(detail: CountryDetail, todayDate: Date?)`. `todayDate` 가 있으면 사진 위에 "오늘의 나라 · M월 d일" 캡슐을 보인다(오늘 탭 전용).
    - `ScrollView` 안에 사진 → 제목 → 정보 카드 → 나라 상황 → 기도제목 → 출처 순으로 둔다.
    - 내부에 `@State isShowingDefinition` 을 두고 `.sheet` 로 `UnreachedDefinitionView` 를 띄운다.
  - `CountryHeroImage.swift`: 16:9 사진 또는 자리표시.
  - `CountryTitleView.swift`: 국기 + 국가명(제목 서체, Serif 28 은 가장 가까운 `TypographyTokens` 단계) + "지역 · 대륙".
  - `CountryInfoCard.swift`: 지도 + 인구/주요 종교, 종교 비율, 미전도 현황(i 버튼 콜백).
  - `CountryMapView.swift`: 결정 사항의 지도 뷰. 3:2 비율, 모서리 10.
  - `ReligionBarView.swift`, `ReligionLegendView.swift`: 막대(칸 사이 2pt, 최소 3pt)와 2열 범례. 접근성 라벨은 "기독교 29.9%, …" 한 줄로 합친다.
  - `UnreachedStatView.swift`: %(크게, 강조색) + 부분/전체(작게). 수 표시는 `IntegerFormatStyle` 이다. 한국어 "48.7만"처럼 만 단위로 줄이는 방식은 구현 중 확인한다(`.notation(.compactName)` 의 ko 결과를 본다).
  - `CountrySituationSection.swift`, `PrayerTopicsList.swift`, `CountrySourceFooter.swift`:
    - 출처 + "Data provided by Joshua Project" 링크 + "모든 수치는 추정치입니다" + 작성일.
    - 링크 URL 은 `enum` 상수로 둔다.
  - `PrayButtonBar.swift` (public):
    - `init(countryName:isPrayed:action:)`. 호출부가 `.safeAreaInset(edge: .bottom)` 으로 붙인다.
    - 기도 전과 후 두 상태를 그린다. 기도 후 스타일은 `SecondaryButtonStyle` 이 맞는지 보고, 안 맞으면 이 파일 안에 전용 스타일을 둔다.
  - `UnreachedDefinitionView.swift` (public): 미전도 기준 시트 내용. `AppFittedSheet` 로 감싼다. "확인"을 누르면 닫는다.
  - `Religion+Display.swift`: 종교 → 이름 문구와 → `ColorTokens` 색 매핑. `Continent+Display.swift`: 대륙 이름.
  - `CountryDetail+Display.swift`: 국가명(`Locale.current.localizedString(forRegionCode:)`, 없으면 iso2).
  - `Resources/Localizable.xcstrings`: 이 모듈의 한국어 문구.
- **변경:**
  - 수치는 각 파일 하단 `private enum Layout` 에 둔다.
  - "<나라>을 위해 기도했어요" 의 조사 처리는 구현 중 확인한다. 받침에 따라 을/를이 바뀐다. 서버 문구를 쓰거나 "<나라>을(를)" 같은 대체 문구를 쓰는 안이 있다. 결정하기 전에 사용자에게 묻는다.
  - 각 파일에 `#Preview` 를 단다(라이트와 다크, `.appPreview()`).
- **검증:** build. Xcode 미리보기 또는 다음 단계의 실행 화면을 `Main` / `D_Main` 대지와 나란히 놓고 본다.

### 6. 화면 이동 배선 (App)

- **파일:**
  - `App/Sources/DI/AppContainer+Navigation.swift`
  - `App/Sources/DI/AppContainer+{Today,World,MyPrayer,Settings}.swift`
  - `App/Sources/Navigation/TabRootView.swift`
  - 각 피처 `*View.swift` 의 init
  - 각 `*DemoApp.swift`
  - `Modules/Features/MyPrayer/Interface/Sources/MyPrayerRoute.swift`
  - `Modules/Features/Settings/Interface/Sources/SettingsRoute.swift`
  - `Modules/Features/MyPrayer/Project.swift`: 의존성에 `.module(.featureInterface("World"))` 와 `.module(.domain)`.
  - `Modules/Features/Settings/Project.swift`: `.module(.domain)`.
- **변경:**
  - `makeView(for: AppRoute, router:)` 가 router 를 피처별 `makeView(for:router:)` 로 넘긴다.
  - `makeXxxView()` 는 `makeXxxView(router:)` 로 바꾸고, `TabRootView.root` 가 `router.router(for: tab)` 을 넘긴다.
  - Route 에 `case prayedCountries` (MyPrayer) 와 `case language` (Settings) 를 더한다.
  - 피처 화면 init 에 `router: any Routing` 과 표시 데이터를 받는다. 이 단계에서는 화면 본문을 자리표시로 둔다.
  - 데모 앱은 `Navigation.Router()` 를 넘기고, 새 Route 를 `navigationDestination` 에 더한다.
- **검증:**
  - build, test. 앱을 실행해 탭 전환이 되는지 본다.
  - `AppRouteTests` 와 피처 테스트에 새 case 를 더한다(테스트 전략 참조).

### 7. 오늘 탭

- **파일:** `Modules/Features/Today/Sources/TodayView.swift`, `Modules/Features/Today/Resources/Localizable.xcstrings`.
- **변경:**
  - `TodayView(detail:router:)` 는 `CountryProfileView(detail:todayDate:)` 에 `PrayButtonBar` 를 붙이고, `@State isPrayed` 를 둔다.
  - 사진이 맨 위에 붙도록 내비게이션 바를 숨기고 `ignoresSafeArea(edges: .top)` 를 건다. 상태 표시줄 위 글자 대비는 구현 중 확인한다.
  - App 의 `makeTodayView` 가 `CountryDetail.sample` 을 넘긴다.
- **검증:** 앱을 실행하면 첫 화면이 오늘의 나라다. `Main` / `D_Main` 대지와 비교한다. 버튼을 누르면 기도 후 상태로 바뀐다. i 버튼을 누르면 시트가 뜬다.

### 8. 세계 탭: 현황 카드, 검색, 대륙 탭

- **파일:** `Modules/Features/World/Sources/` 의 `WorldView.swift`, `WorldSummaryCard.swift`, `ContinentTabBar.swift`, `ContinentFilter.swift`(전체 + 5대륙과 개수), `Resources/Localizable.xcstrings`.
- **변경:**
  - `WorldView(summary:countries:router:)` 를 만든다.
  - 큰 제목 "세계": 제목 서체로 직접 그릴지, `navigationTitle` + 큰 제목을 쓸지 정한다. 시안은 Serif 30 이다. 시스템 큰 제목은 서체를 바꾸기 어려우므로 직접 그리고 내비게이션 바를 숨기는 쪽을 권장한다.
  - 세계 현황 카드의 i 버튼은 `UnreachedDefinitionView` 시트를 연다.
  - 검색어와 선택한 대륙은 `@State` 로 둔다.
  - 대륙별 국가 수(197/48/54/46/35/14)는 샘플 데이터에 둔다. 목록이 34개국뿐이라 계산하지 않는다.
- **검증:** build. 실행해서 `World` 대지 윗부분과 비교한다.

### 9. 세계 탭: 국가 목록, 핀, 초성 색인

- **파일:** `CountryListView.swift`, `CountryListRow.swift`, `PinnedCountriesSection.swift`, `IndexBar.swift`, `IndexKey.swift`, `Modules/Features/World/Tests/IndexKeyTests.swift`.
- **변경:**
  - 결정 사항의 `List` 구성으로 만든다.
  - `@State pinned: [String]` (순서 유지)을 두고 핀을 토글한다.
    - 행의 핀 버튼.
    - `swipeActions` 의 고정 / 고정 해제.
    - `contextMenu` 의 고정 / 고정 해제.
    - 고정한 나라 섹션에서 `onMove` 로 순서를 바꾼다.
  - 행을 누르면 `router.push(WorldRoute.country(iso2:))` 를 부른다.
  - 검색과 대륙 필터를 적용하고 고정한 나라를 위로 올린다. 결과가 없으면 "검색 결과가 없어요" 를 보인다.
  - 하단에 Joshua Project / M49 표기를 둔다.
- **검증:**
  - `test -only-testing:WorldTests/IndexKeyTests`.
  - 실행해서 밀기, 길게 누르기, 핀 토글, 초성 색인 이동, 검색 결과 없음을 확인한다.
  - 고정한 나라 끌어서 순서 바꾸기는 위험 요소를 확인한다.

### 10. 국가 상세

- **파일:** `Modules/Features/World/Sources/CountryDetailView.swift`, `App/Sources/DI/AppContainer+World.swift`.
- **변경:**
  - `CountryDetailView(detail:router:)` 는 `CountryProfileView(detail:todayDate: nil)` + `PrayButtonBar` + 툴바 핀 버튼(`@State`)으로 만든다.
  - App 은 `.country(iso2)` 를 결정 사항의 "국가 상세 데이터" 규칙대로 샘플에서 찾는다.
  - 상세에서는 뒤로 버튼이 보여야 하므로 내비게이션 바를 투명하게 두고 사진 위에 겹친다. 시각 확인이 필요하다.
- **검증:** 세계 목록에서 진입하면 뒤로, 핀, 기도 버튼이 동작한다. 딥링크 `allends://world/countries/MM` 으로도 열리는지 본다(`xcrun simctl openurl`, UDID 는 xcbuild.sh udid).

### 11. 나의 기도 탭과 기도한 나라

- **파일:**
  - `Modules/Features/MyPrayer/Sources/` 의 `MyPrayerView.swift`, `StreakCard.swift`, `PrayerStatCard.swift`, `PrayedCountriesCard.swift`, `ReminderSection.swift`, `PrayedCountriesView.swift`, `PrayedCountrySort.swift`, `Resources/Localizable.xcstrings`.
  - `App/Sources/DI/AppContainer+MyPrayer.swift`.
- **변경:**
  - `MyPrayerView(summary:router:)`:
    - '자세히' → `router.push(MyPrayerRoute.prayedCountries)`.
    - 진행 막대는 `AppLinearProgressViewStyle` 이 시안과 맞으면 쓴다.
  - 알림 섹션:
    - `@State isReminderOn`, `@State times: [DateComponents]` (샘플 7:00, 12:30, 21:00).
    - 시간 행은 `DatePicker(displayedComponents: .hourAndMinute)` compact 와 삭제 버튼이다.
    - 추가 버튼은 3개면 비활성이 되고 문구가 바뀐다.
    - 토글은 `AppSwitchToggleStyle` 이다.
  - `PrayedCountriesView(summary:records:router:)`:
    - 최신순 / 횟수순 세그먼트(`@State`). 횟수가 같으면 최신순으로 정렬한다.
    - 행을 누르면 `router.push(WorldRoute.country(iso2:))`.
    - 날짜는 `Date.FormatStyle` 의 월·일이다.
- **검증:** `MyPrayer` / `PrayerRecords` 대지와 비교한다. '자세히' → 목록 → 국가 상세로 이동되는지, 정렬이 바뀌는지 본다.

### 12. 설정 탭과 언어 선택

- **파일:**
  - `Modules/Features/Settings/Sources/` 의 `SettingsView.swift`, `AppearanceModePicker.swift`, `AppearanceMode.swift`(system/light/dark), `LanguageSelectionView.swift`, `Resources/Localizable.xcstrings`.
  - `App/Sources/DI/AppContainer+Settings.swift`.
- **변경:**
  - `SettingsView(appVersion:latestVersion:router:)`:
    - 현재 버전은 App 이 `Bundle.main` 의 `CFBundleShortVersionString` 을 읽어 넘긴다. 키는 상수로 둔다.
    - 최신 버전은 샘플 값이다. 최신이 현재보다 높을 때만 "업데이트" 캡슐을 보인다(비교는 문자열 동등 비교로 충분하다. 기능 단계에서 바꾼다).
  - 화면 모드는 `@State` 3분할 세그먼트로 둔다. 적용하지 않는다.
  - '앱 언어' 행 → `router.push(SettingsRoute.language)`.
    - `LanguageSelectionView` 는 `AppLanguage` 7개를 각 언어의 자기 이름(endonym)으로 보이고 `@State` 로 체크한다.
    - `AppLanguage` 에 표시 이름이 있는지 구현 중 확인한다.
  - 오류 신고와 업데이트는 버튼 모양만 두고 동작하지 않는다(빈 action).
  - 출처 링크(Joshua Project)는 `Link` 로 연다. URL 은 상수다.
  - 하단 "Olive Bridge" 는 브랜드명이라 번역하지 않는다. 이 처리는 구현 중 확인한다. 번역하지 않는 문자열은 xcstrings 에 `shouldTranslate: false` 로 둔다.
- **검증:** `Settings` / `D_Settings` 와 비교한다. 언어 선택으로 이동되는지 본다.

### 13. 문구 정리와 서체 서브셋

- **파일:** 모든 `Localizable.xcstrings`, `Scripts/font-subset.sh` 의 산출물(위치는 스크립트 확인).
- **변경:**
  - 빌드 후 카탈로그에 새 키가 다 들어갔는지 본다. Xcode 빌드가 자동으로 추출하는지는 구현 중 확인하고, 안 되면 직접 추가한다.
  - `Scripts/font-subset.sh` 를 실행한다. `docs/deferred-fixes.md` 에 "샘플 데이터 제거(기능 단계)"와 "다크 종교 색 4개 시안 확정"을 더한다.
- **검증:**
  - build, test.
  - 라이트와 다크로 7개 화면을 시안과 나란히 확인한다.
  - 큰 글자(Dynamic Type XL 이상)에서 정보 카드와 세계 현황 2열이 넘치지 않는지 본다.

## 테스트 전략

- **`ReligionBreakdownTests`** (Domain):
  - `segments_기독교0퍼센트_맨앞에0으로포함`
  - `segments_큰종교3개이상_상위2개만비율순`
  - `segments_기타와미상_상위선정에서빠지고기타에합산`
  - `segments_남는종교없음_기타칸없음`
  - `primary_기타로묶이기전_가장큰종교`
  - 시안 `Religion` 대지의 예시 1~3을 입력으로 쓴다.
    - 예시 1: 이슬람 96 / 기독교 2 / 무종교 1.2 / 기타 0.6 / 미상 0.2.
    - 예시 2: 불교 38 / 기독교 30 / 무종교 22 / 민족 7 / 이슬람 2 / 기타 1.
    - 예시 3: 힌두 52 / 민족 18 / 이슬람 14 / 기독교 9 / 불교 4 / 무종교 2 / 기타 0.7 / 미상 0.3.
- **`CountryFlagTests`** (Domain):
  - `emoji_대문자두글자_국기반환` (KR → 🇰🇷)
  - `emoji_소문자또는길이틀림_nil`
- **`IndexKeyTests`** (World):
  - `key_한글_초성반환`
  - `key_쌍자음_기본자음으로합침` (까 → ㄱ)
  - `key_라틴문자_대문자첫글자` (é → E)
  - `key_빈문자열_기본키`
- **Route:**
  - `MyPrayerTests`, `SettingsTests` 에 새 case 의 동등성 테스트를 더한다.
  - `AppRouteTests` 에 `AppRoute(MyPrayerRoute.prayedCountries)` 가 `.myPrayer(.prayedCountries)` 를 돌려주는 테스트를 더한다. 파일의 기존 스타일을 따른다.
- **기존 테스트:**
  - `DesignTokenTests` 와 `ComponentSnapshotTests` 가 3단계 뒤에도 통과해야 한다.
  - 피처 테스트의 `.main` 테스트는 그대로 둔다.
- **화면:** 이번에는 스냅숏 테스트를 더하지 않는다. 시각 확인은 실행 화면과 시안을 비교해서 한다.

## 위험 요소

| 위험 | 가능성 | 대응 |
| --- | --- | --- |
| core 모듈끼리의 의존이 `mayDepend` 에 없어 generate 가 소리 없이 실패한다 | 높음 | 4단계에서 규칙을 먼저 더한다. 실패하면 `--tuist-dump` 명령으로 문구를 본다 |
| `new-module.sh` 가 core 모듈에 리소스 번들이나 등록을 예상과 다르게 만든다 | 중간 | 스크립트 결과를 diff 로 확인한다. `Module.all` 과 `withDemoApp` 등록을 확인한다 |
| `List` 로 시안의 둥근 카드, 20pt 여백, 오른쪽 초성 색인을 맞추기 어렵다 | 중간 | `contentMargins`, `listSectionSpacing`, `listRowInsets` 로 맞춘다. 맞지 않으면 ScrollView + LazyVStack 으로 바꾸고, 밀기와 순서 바꾸기는 길게 누르기 메뉴로 대신한다. 바꿀 때는 사용자에게 알린다 |
| `List` 에서 `contextMenu`(길게 누르기)와 `onMove`(끌기)가 충돌한다 | 중간 | 고정한 나라 섹션은 편집 모드 버튼을 두고 그때만 `onMove` 를 켠다. 구현 중 확인 |
| 다크 종교 색 4개(이슬람, 힌두교, 민족 종교, 미상)의 시안이 없다 | 확정 | 임시 값을 넣고 `docs/deferred-fixes.md` 에 남긴다. 사용자에게 시안 추가를 요청한다 |
| "<나라>을/를" 조사 | 확정 | 5단계에서 사용자에게 묻는다. 7개 언어 번역 때 문구 구조도 다시 본다 |
| `accentSubtle`(#F7F8FC)이 흰 카드 위에서 거의 안 보인다 (deferred-fixes 4) | 중간 | 고정한 나라 행 배경은 시안의 `#F1F4FB` 이다. 기존 토큰과 다르므로 토큰을 새로 둘지 `accentSubtle` 을 고칠지 3단계에서 정한다. 대비 테스트를 같이 확인한다 |
| 제목 서체가 간체·번체에서도 한국어 Noto Serif 로 고정된다 (deferred-fixes 3) | 확정 | 이번에는 한국어만 확인하므로 영향이 없다. 번역 단계에서 처리한다 |
| 피처 4개가 자기 Interface 와 Navigation 을 import 하지 않아 생기는 중복 의존 문제 (deferred-fixes 6) | 낮음 | 이번에 Routing 을 import 하므로 해소될 수 있다. `tuist inspect dependencies` 결과를 본다 |
| 사진이 위로 붙는 화면에서 상태 표시줄과 뒤로 버튼이 안 보인다 | 중간 | 사진 위에 아래로 갈수록 투명해지는 그라데이션이나 버튼 바탕을 두는 안을 시각 확인 뒤에 사용자에게 보인다 |
| 샘플 데이터가 Release 빌드에 들어간다 | 확정 | 출시 전 기능 단계에서 지운다. deferred-fixes 에 기록한다 |
| swiftformat 0.64.7 과 mise 0.63.0 이 어긋나 포맷 훅 결과가 달라진다 | 중간 | 구현 전에 `mise install` 을 하고 셸에서 mise 를 활성화한다 |

## 롤백

- 단계마다 커밋이 하나라 `git revert <커밋>` 으로 되돌린다.
- 4단계(모듈 추가)를 되돌릴 때는 5·7·10단계가 그 모듈에 의존하므로 역순으로 되돌린다.
- Route case 추가(6단계)는 딥링크 형식을 바꾸지 않아 되돌려도 외부 영향이 없다.
- 작업 브랜치 `claude/ios-view-implementation-31811f` 에서만 작업한다. `main` 에는 PR 로만 들어간다.
