# Tracking

사용자 행동 이벤트를 기록하는 창구. 무엇을 기록할지는 피처가 정하고, 어디로 보낼지는 App이 꽂는다. 지금은 로그(`LoggerEventTracker`)로만 남긴다.
이 모듈은 전송 수단을 모른다.

**iOS 17.0+ / Xcode 27+ / Swift 6 · Foundation과 `os`만 import한다**

---

## 구성

```
Modules/Core/Tracking/
├── Sources/
│   ├── EventTracking.swift        기록 창구 프로토콜. 피처가 주입받는다
│   ├── TrackingEvent.swift        이벤트 하나(이름, 파라미터)
│   ├── TrackingValue.swift        파라미터 값(string, int, double)
│   └── LoggerEventTracker.swift   os.Logger 로만 남기는 기본 구현
├── Testing/Sources/               (TrackingTesting)
│   └── SpyEventTracker.swift      받은 이벤트를 기록
└── Tests/

App/Sources/
└── DI/AppContainer.swift                 빌드 설정과 관계없이 LoggerEventTracker
```

---

## 사용법

### 피처에서 기록하기

피처는 `any EventTracking`을 생성자로 받는다. 구체 타입을 만들지 않는다.

```swift
import Tracking

enum WorldEvent {
    static let regionSelected = "world_region_selected"
}

@Observable
final class WorldViewModel {
    private let tracker: any EventTracking

    init(tracker: any EventTracking) {
        self.tracker = tracker
    }

    func select(region: String) {
        tracker.track(TrackingEvent(name: WorldEvent.regionSelected, parameters: ["region": .string(region)]))
    }
}
```

- 이벤트 이름은 피처 모듈의 `enum` 네임스페이스에 상수로 둔다. 호출부에 문자열을 직접 쓰지 않는다.
- 피처 `Project.swift`의 `dependencies`에 `.module(.tracking)`을 추가한다.
- `track(_:)`은 동기이고 실패를 돌려주지 않는다.
- **기도 기록은 보내지 않는다.** 어느 나라를 언제 기도했는지, 핀으로 고정한 나라는 종교 활동 정보라 기기에만 둔다(기획서 "나의 기도 탭").
  "기도 버튼을 눌렀다"처럼 횟수만 셀 때도 나라 코드나 날짜를 파라미터에 넣지 않는다.

### 테스트에서 `SpyEventTracker` 쓰기

테스트 타깃에 `.module(.tracking)`과 `.testing(.tracking)`을 추가한다.

```swift
import Tracking
import TrackingTesting

let tracker = SpyEventTracker()
let viewModel = WorldViewModel(tracker: tracker)

viewModel.select(region: "asia")

#expect(tracker.events.map(\.name) == [WorldEvent.regionSelected])
```

데모 앱이나 프리뷰에서는 `LoggerEventTracker(logger:)`를 쓰면 된다.

### Console에서 보기

`LoggerEventTracker`는 `이벤트: <name> {key=value, ...}` 한 줄을 남긴다. 파라미터는 키 순서로 정렬하고,
사용자 값이 들어갈 수 있어 비공개(`<private>`)로 남긴다. 디버거를 붙이면 값이 보인다.

---

## 이름과 파라미터 제약

이 모듈은 이름과 파라미터를 검증하지 않는다. 제약은 전송 수단마다 다르기 때문이다.
지금은 기기 로그로만 남기므로 외부 제약이 없다. 앱 개인정보 레이블에서 제품 상호 작용 수집을 없애려고
Firebase Analytics 는 쓰지 않는다. 나중에 외부 전송 수단을 꽂으면 그 수단의 제약을 여기에 적고,
개인정보 매니페스트(`App/Resources/PrivacyInfo.xcprivacy`)와 앱스토어 개인정보 레이블도 함께 고친다.

이름은 영숫자와 `_`만 쓰고 영문자로 시작하며 40자 이내로 둔다. 대부분의 분석 도구가 받는 형식이다.
