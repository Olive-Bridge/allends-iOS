# 설정에서 앱 글자 크기 조절

## 목표

- 설정 탭의 "화면 모드" 아래에 "글자 크기" 섹션이 있고, 세그먼트 4칸 `시스템 · 작게 · 보통 · 크게` 중 하나를 고른다.
- 고르는 즉시 앱 전체(탭 4개, 국가 상세, 시트, 업데이트·공지 화면)의 글자가 그 크기로 다시 그려진다. 재시작할 필요가 없다.
- 기본값은 `시스템`이다. 이때는 지금처럼 기기의 Dynamic Type 설정을 그대로 따른다(접근성 크기 포함).
- 고른 값은 다음 실행에도 남는다. 저장값을 해석하지 못하면 보고하고 `시스템`으로 둔다.
- 앱에서 고를 수 있는 가장 큰 크기는 일반 단계(`xxLarge`, 구현 뒤 `xLarge` 에서 올림)까지다. 접근성 크기(accessibility1~5)는 `시스템`을 골랐을 때 기기 설정으로만 쓴다.
- 7개 언어 문구가 있고, 전체 테스트가 통과한다.

## 범위 밖

- 토큰 크기 자체의 조정(`TypographyTokens.standard` 값). 15pt `bodyReading` 은 별도 변경이다(아래 "전제"의 선행 작업).
- 연속 슬라이더, 미리보기 문장, 접근성 크기를 앱 안에서 고르는 기능.
- 시스템이 그리는 UI(알림 권한 창, `alert`/`confirmationDialog` 의 시스템 문구, Firebase 가 띄우는 UI)와 UIKit `traitCollection`. 위젯·알림 확장은 없으므로 App Group 저장도 필요 없다.
- 고정 크기 `.system(size:)` 를 쓰는 `AppToggleStyle.swift:149` 의 체크 표시.

## 전제

### 선행 작업

작업 트리의 `feat/small-text-size` 브랜치에 커밋하지 않은 15pt `bodyReading` 토큰 변경이 있다
(`TypographyTokens.swift`, `CountrySituationSection.swift`, `SettingsView.swift:249`, `CountryListRow.swift:33`).
이 계획과 따로 먼저 커밋하거나 PR 로 나눌지 사용자에게 확인하고 시작한다. 이 계획은 그 변경 위에서 진행해도 충돌하지 않는다.

### 글자가 크기를 정하는 경로 (저장소 조사)

- 모든 화면 글자는 `.appText(\.토큰)`(약 142곳)을 거쳐 `ScaledFontModifier`
  (`Modules/Core/DesignSystem/Sources/Modifiers/TextStyleModifier.swift:14-40`)로 간다.
  이 모디파이어는 `@ScaledMetric(relativeTo: token.textStyle)` 로 크기와 행간을 키우므로 환경의 `dynamicTypeSize` 를 따른다.
- 토큰을 거치지 않는 `.font(.title2)` 등(`CountryTitleView.swift:22`, `DefinitionInfoButton.swift:24`, `ReminderSection.swift:111`,
  `PrayedCountriesView.swift:119`, `CountryListRow.swift:29,43`)도 텍스트 스타일 폰트라 같은 환경값을 따른다. `AppIcon` 은 `@ScaledMetric(.body)` 다.
- `isAccessibilitySize` 로 가로·세로 배치를 바꾸는 분기(`Modules/Core/DesignSystem/Sources/Modifiers/AccessibilityModifiers.swift:143`)가 있다.
  앱 선택은 `xxLarge` 까지라 이 분기는 `시스템` + 기기 접근성 크기일 때만 켜진다(지금과 같음).

### 앱 안 설정의 기존 방식 (따를 기준)

- `App/Sources/DI/AppPreferences.swift:18-86` — `@MainActor @Observable`. 화면 모드는 `KeyValueStore` + `SettingKey`(`:84-86`)로 저장.
  읽기 실패는 `reporter.reportPersistenceFailure` 후 기본값(`:54-60`), 저장 실패는 보고만 하고 화면은 새 값을 쓴다(`:63-72`).
- `Modules/Core/Domain/Sources/AppPreferencesControlling.swift:13-20` — 피처가 받는 프로토콜. Domain 은 SwiftUI 를 import 하지 않는다.
- `Modules/Core/Domain/Sources/AppearanceMode.swift` — 저장 원시값 enum 의 모형(`String, CaseIterable, Codable, Hashable, Sendable`, 원시값 변경 금지 주석).
- `Modules/Core/Domain/Testing/Sources/StubAppPreferences.swift` — init 기본값이 있어 호출부 6곳(Settings·Today·World 테스트와 데모 앱)이 인자 없이 만든다.
- `App/Sources/AllEndsApp.swift:25-29` — 루트에서 `.id(language)`, `.theme(...)`, `.environment(\.locale, ...)`, `.preferredColorScheme(...)` 를 건다.
  루트는 `ZStack { RootView; AppGateView }` 라 업데이트·공지 화면도 같은 환경을 받는다.
  `RootView.swift:24,27` 의 `.sheet`/`.fullScreenCover` 는 그 안쪽에 있다.
- 설정 UI: `Modules/Features/Settings/Sources/SettingsView.swift:31-33`(화면 모드 Binding), `:44-46`(화면 모드 섹션),
  `AppearanceModePicker.swift`(3칸 세그먼트, `AppearanceMode` 전용), `AppearanceMode+Display.swift`(표시 문구),
  `SettingsViewModel.swift:35-45`(appearance 읽기·쓰기).

### 쓰기로 한 API (플랫폼 조사)

| 심볼 | 도입 | 용도 |
|---|---|---|
| `View.dynamicTypeSize(_ size: DynamicTypeSize)` | iOS 15 | 루트에서 하위 전체의 크기를 고정. https://developer.apple.com/documentation/swiftui/view/dynamictypesize(_:) |
| `enum DynamicTypeSize` | iOS 15 | `.small`, `.large`(시스템 기본), `.xxLarge` 로 매핑. https://developer.apple.com/documentation/swiftui/dynamictypesize |

최소 지원 iOS 17.0 이므로 폴백이 필요 없다. 새 의존성·Info.plist 키·권한도 없다.

### 알려진 함정

- `.dynamicTypeSize(x)` 를 걸면 기기 설정 변경을 무시한다. 그래서 `시스템` 일 때는 크기를 고정하지 않는다.
  **D3로 대체됨**: 모디파이어를 분기로 빼면 `시스템` 과 다른 칸을 오갈 때 하위 트리 identity 가 바뀌어 `@State` 가 초기화된다(리뷰 R1-1).
  모디파이어는 항상 걸고, `시스템` 이면 범위 `.xSmall ... .accessibility5` 를 건다(`docs/reviews/feat-small-text-size.md` D3).
- `@ScaledMetric` 이 `.dynamicTypeSize` 덮어쓰기를 따른다는 문서상 명시는 없다. 구현 중 시뮬레이터로 확인한다.
- 시트·풀스크린 커버가 루트 환경값을 물려받는지 구현 중 확인한다. 안 받으면 `RootView` 의 모달 내용에도 같은 모디파이어를 건다.
- Domain 은 SwiftUI 를 모르므로 `DynamicTypeSize` 매핑은 App 타깃에 둔다.
- 새 문구를 `*.xcstrings` 에 넣으면 `Scripts/font-subset.sh` 를 다시 돌린다(CLAUDE.md).

### 조사 간 충돌과 정리

| 충돌 | 정리 |
|---|---|
| 플랫폼 조사는 `@AppStorage` 저장을 권하지만, 저장소는 `AppPreferences` + `KeyValueStore` + `SettingKey` 로 설정을 저장·보고한다 | 저장소 방식을 따른다. 저장 실패 보고, 테스트용 `InMemoryKeyValueStore`, 프로토콜 주입이 이미 있다 |
| 플랫폼 조사는 `DynamicTypeSize` 를 그대로 저장하는 예를 들지만, Domain 은 SwiftUI 를 import 하지 않는다 | Domain 에 자체 enum `AppTextSize` 를 두고 App 에서 `DynamicTypeSize?` 로 바꾼다 |
| 플랫폼 조사는 UIKit 은 `traitOverrides` 로 맞추라고 하지만, 저장소의 UIKit 화면은 시스템 창뿐이다 | 범위 밖으로 둔다 |

## 결정 사항

| 결정 | 선택 | 이유 |
|---|---|---|
| 반영 방식 | 루트에 `.dynamicTypeSize(_:)` 조건부 적용(접근법 A) | 토큰·`@ScaledMetric`·텍스트 스타일 폰트가 모두 같은 환경값을 읽어 한 곳으로 앱 전체가 바뀐다. 토큰 배율(B)은 모든 호출부가 배율을 읽어야 해 누락되기 쉽다 |
| 선택 UI | 세그먼트 4칸 `시스템 · 작게 · 보통 · 크게` | 사용자 선택. 화면 모드와 같은 모양 |
| 단계 매핑 | 작게 `.small`, 보통 `.large`, 크게 `.xLarge` | `.large` 가 시스템 기본이라 "보통"이 지금 디자인 크기와 같다. 본문 기준 약 −2pt / 0 / +2pt. 차이가 약하면 크게를 `.xxLarge` 로 바꿀지 구현 중 확인 |
| 최대 크기 | 일반 단계까지 | 사용자 선택. 앱 선택으로는 접근성 레이아웃 분기가 켜지지 않아 QA 범위가 지금과 같다 |
| 기본값 | `시스템` | 기존 사용자의 화면이 바뀌지 않는다 |
| 타입 이름·위치 | Domain `AppTextSize`(`system, small, standard, large`), 원시값 String | `AppearanceMode` 와 같은 모형. 원시값은 저장 형식이라 고정 |
| 저장 | `AppPreferences` 에 `SettingKey<AppTextSize>(name: "appTextSize", defaultValue: .system)` | 기존 방식과 같음 |
| 세그먼트 컴포넌트 | `AppearanceModePicker` 를 값 타입에 대해 일반화한 `SettingsSegmentedPicker<Value: Hashable>` 로 바꿔 두 섹션이 함께 쓴다 | 같은 모양 코드의 중복을 피한다. Settings 모듈 안에서만 쓰므로 DesignSystem 으로 올리지 않는다 |

## 변경 계획

### 1. Domain: `AppTextSize` 와 프로토콜 확장

- 파일: `Modules/Core/Domain/Sources/AppTextSize.swift`(새 파일),
  `Modules/Core/Domain/Sources/AppPreferencesControlling.swift`,
  `Modules/Core/Domain/Testing/Sources/StubAppPreferences.swift`
- 변경:
  - `public enum AppTextSize: String, CaseIterable, Codable, Hashable, Sendable { case system, small, standard, large }`.
    `AppearanceMode` 처럼 원시값이 저장 형식이라는 주석을 단다.
  - 프로토콜에 `var textSize: AppTextSize { get }`, `func setTextSize(_ textSize: AppTextSize)` 를 추가한다.
  - Stub 에 `textSize` 저장 프로퍼티와 init 인자 `textSize: AppTextSize = .system` 을 추가한다(기본값이 있어 호출부 6곳은 그대로).
- 검증: `./.claude/scripts/xcbuild.sh build` 가 실패한다. `AppPreferences` 가 아직 프로토콜을 만족하지 않기 때문이다.
  그래서 2단계와 같은 커밋으로 묶는다. 1과 2를 합쳐 한 커밋으로 본다.

### 2. App: 저장과 루트 적용

- 파일: `App/Sources/DI/AppPreferences.swift`, `App/Sources/AllEndsApp.swift`,
  `App/Sources/AppTextSize+DynamicTypeSize.swift`(새 파일, 위치는 App 의 기존 폴더 규칙을 따른다)
- 변경:
  - `AppPreferences` 에 `private(set) var textSize: AppTextSize` 를 추가한다. init 에서 `appearance` 와 같은 방식(실패하면 보고하고 기본값)으로 읽는다.
    `setTextSize` 는 `setAppearance` 와 같은 방식(같은 값이면 무시, 저장 실패는 보고)으로 둔다. `SettingKeys.appTextSize` 를 추가한다.
  - `extension AppTextSize { var dynamicTypeSize: DynamicTypeSize? }` — `system → nil`, `small → .small`, `standard → .large`, `large → .xxLarge`(구현 뒤 사용자 요청으로 `.xLarge` 에서 올림, 리뷰 기록 D7).
  - 모디파이어(**D3로 대체됨**: 처음 계획한 조건부 적용은 리뷰 R1-1 로 바꿨다). 분기 없이 항상 `.dynamicTypeSize(range)` 를 건다.
    `nil` 이면 `.xSmall ... .accessibility5`, 값이 있으면 그 하나로 고정한다(`AppTextSizeRange.range(for:)`, DesignSystem).
    `AllEndsApp.swift` 의 `.theme(...)` 다음 줄에 `.appTextSize(container.preferences.textSize)` 를 건다.
    `.id(language)` 처럼 화면을 다시 만들 필요는 없다. 관찰 추적으로 다시 그린다.
- 검증: 빌드가 통과한다. 단위 테스트(테스트 전략 참고)가 통과한다.
  시뮬레이터에서 기기 설정을 바꾸지 않고 `setTextSize(.large)` 를 부르면 글자가 커지는지 확인한다.
  디버그 메뉴는 없으니 3단계 뒤에 확인해도 된다.

### 3. Settings: 글자 크기 섹션

- 파일: `Modules/Features/Settings/Sources/AppearanceModePicker.swift` → `SettingsSegmentedPicker.swift`(이름 변경·일반화),
  `Modules/Features/Settings/Sources/AppTextSize+Display.swift`(새 파일), `SettingsView.swift`, `SettingsViewModel.swift`,
  `Modules/Features/Settings/Resources/*.xcstrings`
- 변경:
  - `SettingsSegmentedPicker<Value: Hashable>(options: [Value], selection: Binding<Value>, title: (Value) -> String)`.
    기존 모양·애니메이션·`Layout`·접근성 trait 은 그대로 둔다. 화면 모드 섹션도 이것으로 바꾼다.
  - `AppTextSize.title`: 시스템은 기존 키 `"시스템"` 을 다시 쓰고, `"작게"`, `"보통"`, `"크게"` 를 새로 넣는다.
  - `SettingsViewModel` 에 `textSize`, `setTextSize(_:)` 를 추가한다(appearance 와 같은 위임).
  - `SettingsView` 의 화면 모드 섹션 다음에 `SettingsSection(title: "글자 크기")` 를 넣는다.
  - 문구 `"글자 크기"`, `"작게"`, `"보통"`, `"크게"` 를 7개 언어로 넣고 `Scripts/font-subset.sh` 를 다시 돌린다.
- 검증: 빌드와 전체 테스트가 통과한다.
  시뮬레이터에서 각 칸을 눌러 오늘·세계·나의 기도·설정·국가 상세가 바로 바뀌는지 확인한다.
  재실행 뒤에도 값이 유지되는지 본다.
  `시스템` 으로 돌린 뒤 기기 Dynamic Type 을 바꾸면 따라가는지 본다.

### 4. 모달·경계 확인과 정리

- 파일: 필요하면 `App/Sources/Navigation/RootView.swift`
- 변경: 신고 화면의 나라 고르기 시트(`ReportView.swift:85`)와 라우터 시트·풀스크린 커버가 선택 크기를 따르는지 확인한다.
  안 따르면 모달 내용에 `.appTextSize(...)` 를 건다.
  `작게`/`크게` 에서 오늘 탭 위·아래, 세계 탭 목록·색인 바(`IndexBar`), 설정 세그먼트의 글자 잘림을 본다.
- 검증: 위 화면의 시뮬레이터 스크린샷에서 잘림·겹침이 없다.

### 계획 변경 (구현 중, 2026-11-30, 사용자 승인)

- 시뮬레이터 확인 결과 시트(`ReportView.swift:85` 의 나라 고르기)가 루트의 `.dynamicTypeSize` 를 물려받지 않았다
  (테마·로케일 같은 사용자 정의 환경값은 물려받는다).
- 그래서 조건부 모디파이어를 App 이 아니라 `Modules/Core/DesignSystem/Sources/Modifiers/AppTextSizeModifier.swift` 에 둔다.
  `.appTextSize(DynamicTypeSize?)` 는 크기를 걸면서 사용자 정의 환경값 `appTextSizeOverride` 에도 넣고,
  모달 내용은 `.inheritsAppTextSize()` 로 그 값을 다시 건다.
- 적용 위치: `AllEndsApp.swift`(루트), `RootView.swift`(라우터 시트·풀스크린 커버), `ReportView.swift`(나라 고르기 시트).
  `App/Sources/TextSize/AppTextSize+DynamicTypeSize.swift` 의 매핑은 App 에 그대로 둔다.
- `ReminderTimeButton.swift` 의 팝오버는 시스템 휠 `DatePicker` 뿐이라 범위 밖이다. 탭 바 글자도 시스템 `TabView` 가 그려 범위 밖이다.

## 테스트 전략

- `App/Tests/AppPreferencesTests.swift` 에 추가(기존 화면 모드 테스트 `:22-44` 와 같은 모양):
  - 저장된 글자 크기가 없으면 `.system` 이다.
  - `setTextSize` 로 바꾸면 저장되어 새 인스턴스에서도 같다.
  - 저장값을 해석할 수 없으면 보고하고 `.system` 이다.
  - 같은 값을 다시 고르면 저장하지 않는다(필요하면 저장 횟수를 세는 저장소로 확인).
- `App/Tests` 에 매핑 테스트: `system → nil`, `small → .small`, `standard → .large`, `large → .xxLarge`(구현 뒤 사용자 요청으로 `.xLarge` 에서 올림, 리뷰 기록 D7), 모든 경우가 `.accessibility1` 미만이다.
- `Modules/Features/Settings/Tests/SettingsViewModelTests.swift`: `setTextSize` 가 preferences 에 전달되고 `textSize` 가 그 값을 보인다(`:15-24` 의 appearance 테스트와 같은 모양).
- 원시값 고정 테스트: `AppTextSize.allCases.map(\.rawValue) == ["system", "small", "standard", "large"]`(Domain 테스트 위치는 구현 중 확인).
- 스냅샷 테스트(`DesignSystem/Tests/ComponentSnapshotTests.swift`)와 `DesignTokenTests.swift:300` 은 토큰을 건드리지 않으므로 수정할 필요가 없을 것이다.
  실패하면 원인을 확인한다.

## 위험 요소

| 위험 | 가능성 | 대응 |
|---|---|---|
| `@ScaledMetric` 기반 토큰이 루트 `.dynamicTypeSize` 를 따르지 않음 | 낮음 | 2단계 뒤 바로 시뮬레이터로 확인. 안 따르면 계획을 멈추고 접근법 B(토큰 배율)를 사용자와 다시 정한다 |
| 시트·풀스크린 커버가 값을 물려받지 않음 | 중간 | 4단계에서 확인하고 모달 내용에 같은 모디파이어를 건다 |
| `크게`(`.xxLarge`)에서 세그먼트·색인 바·카드 글자 잘림 | 중간 | 4단계 스크린샷 확인. 필요한 곳만 `minimumScaleFactor` 나 줄바꿈 허용 |
| 사용자가 기기를 접근성 크기로 쓰다가 앱에서 `크게` 를 고르면 오히려 작아짐 | 낮음 | 의도된 동작(앱 선택이 우선). `시스템` 이 기본이라 기존 사용자에게는 영향이 없다 |
| 새 문구가 서브셋 폰트에 없어 대체 글꼴로 보임 | 낮음 | `Scripts/font-subset.sh` 재실행. 섹션 제목은 `bodySmall`(산세리프)이라 영향이 작다 |

## 롤백

- 기능 전체: 3단계 커밋 → 1·2단계 커밋 순으로 revert 한다. 저장된 `persistence.appTextSize` 값은 읽는 코드가 없어지면 무시된다(마이그레이션 불필요).
- 빠른 비활성화: `AllEndsApp.swift` 의 `.appTextSize(...)` 한 줄을 빼면 기기 설정만 따르는 지금 동작으로 돌아간다.
