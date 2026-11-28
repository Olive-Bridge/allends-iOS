# FeatureFlags

기능을 켜고 끄는 Bool 플래그를 읽는 창구. 어떤 플래그가 있는지는 피처가 선언하고, 값을 어디서 가져올지는 App이 꽂는다. AllEnds는 지금 선언한 기본값만 쓴다(Firebase Remote Config는 쓰지 않는다).
이 모듈은 값 출처를 모른다.

**iOS 17.0+ / Xcode 27+ / Swift 6 · Foundation과 `os`만 import한다**

---

## 구성

```
Modules/Core/FeatureFlags/
├── Sources/
│   ├── FeatureFlag.swift                  플래그 하나(키, 기본값)
│   ├── FeatureFlagProviding.swift         조회 창구 프로토콜. 피처가 주입받는다
│   └── DefaultFeatureFlagProvider.swift   항상 기본값을 돌려주는 기본 구현
├── Testing/Sources/                       (FeatureFlagsTesting)
│   └── StubFeatureFlagProvider.swift      지정한 플래그만 원하는 값으로
└── Tests/

App/Sources/
└── DI/AppContainer.swift   지금은 항상 DefaultFeatureFlagProvider. AllEnds 는 Firebase Remote Config 를 쓰지 않고
                            원격 설정을 자체 서버(GET /v1/config)에서 받는다. 서버 값으로 플래그를 바꿀 일이 생기면
                            그 응답을 읽는 FeatureFlagProviding 구현을 App 에 둔다.
```

---

## 사용법

### 플래그 선언하기

피처가 자기 모듈에서 `FeatureFlag`를 확장해 선언한다. 기본값은 이 선언이 유일한 출처다(서버나 plist에 기본값을 따로 두지 않는다).

```swift
import FeatureFlags

extension FeatureFlag {
    static let todayShareButton = FeatureFlag(key: "today_share_button_enabled", defaultValue: false)   // 예시
}
```

- 키는 나중에 서버 원격 설정에서 값을 받게 되면 그 응답의 키와 같게 둔다.
- 기본값은 "원격 값을 한 번도 받지 못했을 때"의 동작이다. 안전한 쪽(대개 `false`)으로 둔다.

### 피처에서 읽기

```swift
@Observable
final class TodayViewModel {
    private let featureFlags: any FeatureFlagProviding

    init(featureFlags: any FeatureFlagProviding) {
        self.featureFlags = featureFlags
    }

    var showsShareButton: Bool {
        featureFlags.isEnabled(.todayShareButton)
    }
}
```

- 피처 `Project.swift`의 `dependencies`에 `.module(.featureFlags)`를 추가한다.

### 테스트에서 `StubFeatureFlagProvider` 쓰기

테스트 타깃에 `.module(.featureFlags)`와 `.testing(.featureFlags)`를 추가한다.

```swift
import FeatureFlags
import FeatureFlagsTesting

let viewModel = TodayViewModel(featureFlags: StubFeatureFlagProvider(overrides: [.todayShareButton: true]))

#expect(viewModel.showsShareButton)
```

데모 앱이나 프리뷰에서는 `DefaultFeatureFlagProvider()`를 쓰면 된다.

---

## 값이 반영되는 시점

지금은 원격 값이 없어 항상 `defaultValue`다. 원격 설정은 자체 서버의 `GET /v1/config`(업데이트 정책·공지)를 쓰기로 했고,
플래그까지 서버에서 받게 되면 그 응답을 읽는 `FeatureFlagProviding` 구현을 App에 두고 `AppContainer`에서 바꿔 꽂는다.
그때 다음을 정해 이 절을 고친다.

- 앱 시작 직후, 응답을 받기 전에 무엇을 읽을지(지난 값 또는 `defaultValue`)
- 이미 그린 화면이 바뀐 값을 다시 읽을지

플래그를 쓰는 피처는 이 점을 보고 읽는 시점을 정한다. 화면이 도중에 바뀌면 안 되는 플래그는 화면을 만들 때 한 번만 읽는다.
