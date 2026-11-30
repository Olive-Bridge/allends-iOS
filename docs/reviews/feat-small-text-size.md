# 리뷰 결정 기록: feat/small-text-size

계획: `docs/plans/2026-11-30-app-text-size.md`. 선행 커밋 `10da47f`(15pt `bodyReading` 토큰)을 함께 본다.

## 확정 결정

다음 리뷰는 이 결정을 기준으로 본다. 뒤집으려면 `번복 제안`으로 이유를 적는다.

| # | 결정 | 이유 |
|---|---|---|
| D1 | 글자 크기는 루트의 `.dynamicTypeSize(_:)` 하나로 앱 전체에 건다. 선택지는 `시스템·작게·보통·크게`, 매핑은 `nil·.small·.large·.xxLarge`(크게는 D7에서 올림) | 토큰·`@ScaledMetric`·텍스트 스타일 폰트가 모두 같은 환경값을 읽는다. 앱 선택은 일반 단계까지라 접근성 배치 분기가 켜지지 않는다(계획) |
| D2 | 모디파이어는 DesignSystem `AppTextSizeModifier.swift` 에 두고, 고른 값을 환경값 `appTextSizeOverride` 에도 넣는다. 시트·풀스크린 커버 내용은 `.inheritsAppTextSize()` 로 다시 건다(`RootView`, `ReportView` 나라 고르기) | 시뮬레이터에서 시트가 루트의 `.dynamicTypeSize` 를 물려받지 않았다. 사용자 정의 환경값은 물려받는다. Settings 모듈에서도 써야 해 App 이 아닌 DesignSystem 에 둔다(계획 변경, 사용자 승인) |
| D3 | 모디파이어는 분기 없이 항상 범위 버전 `.dynamicTypeSize(range)` 를 건다. `nil` 이면 `.xSmall ... .accessibility5` 전 범위, 고른 값이면 그 하나로 고정한다(`AppTextSizeRange.range(for:)`) | `if let` 분기는 `_ConditionalContent` 라 `시스템` 과 다른 칸을 오갈 때 하위 트리 전체의 identity 가 바뀌어 `@State` 가 초기화된다(R1-1). 전 범위는 기기 설정(접근성 크기 포함)을 그대로 따른다 |
| D4 | 설정 세그먼트 문구는 한 줄로 두고 `minimumScaleFactor(0.6)` 로 줄인다 | 4칸이라 `시스템` + 기기 접근성 크기에서 긴 문구가 단어 중간에 줄바꿈될 수 있다(R1-5). AX5 에서 한 줄로 들어가는 것을 확인했다 |
| D5 | "보통" 영어는 `Medium` | 옆 칸 `System` 과 함께 `Default` 는 "기기 기본값"으로 읽힌다(R1-4) |
| D6 | 탭 바 글자, `confirmationDialog`, 알림 시간 휠 `DatePicker` 팝오버는 기기 크기를 따른다 | 시스템이 그리는 UI 라 계획의 범위 밖이다 |
| D7 | `크게` 는 `.xxLarge`(본문 약 +4pt) | 2라운드 뒤 사용자 요청: `.xLarge`(+2pt)는 차이가 약했다. 계획의 "차이가 약하면 `.xxLarge`" 대안이다. 일반 단계라 접근성 배치 분기는 여전히 켜지지 않고, 시뮬레이터에서 설정·오늘·세계 탭 잘림이 없었다 |

## 라운드 이력

### 1라운드

- 리뷰 기준 스냅샷: `1f4fd15f8914ac1f391ae4b32e79b9bc7b1ed087`
- 처리(사용자 요청: 전부 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R1-1 | 반영 | 분기를 없애고 범위 버전을 항상 건다(D3). 시뮬레이터에서 `시스템`→`작게` 전환 뒤 세계 탭 대륙 필터가 남는 것을 확인 |
| R1-2 | 반영 | `AppTextSizeRange.range(for:)` 를 순수 함수로 빼고 `AppTextSizeRangeTests`(nil 전 범위, `.small` 고정) 추가 |
| R1-3 | 반영 | 원시값 고정 테스트를 `Modules/Core/Domain/Tests/AppTextSizeTests.swift` 로 옮겼다 |
| R1-4 | 반영 | 영어 `Default` → `Medium`(D5). `font-subset.sh` 다시 실행 |
| R1-5 | 반영 | `lineLimit(1)` + `minimumScaleFactor` + 좌우 `xxs` 여백(D4). AX3·AX5 스크린샷 확인 |

### 2라운드

- 리뷰 기준 스냅샷: `a1455fe13392f6dbd357010b9a7e83b695aee46b`
- 처리(사용자 요청: 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R2-1 | 반영 | `AppTextSize.dynamicTypeSize` 주석을 "`nil` 이면 고정하지 않고 전 범위를 건다"로 고쳤다(D3) |
| R2-2 | 반영 | 계획 문서의 조건부 적용 두 줄에 "D3로 대체됨"과 바뀐 방식을 적었다 |

같은 라운드에 사용자 요청으로 문서를 맞췄다(코드 변경 없음).
- `../Docs/기획서.md`: 설정 탭 묶음 순서와 표에 글자 크기, "글자 크기 설정" 설명, 서체 단계를 여덟 단계(15pt 포함)로
- `Modules/Core/DesignSystem/README.md`: 오래된 토큰 크기(32·26…)를 지금 값 표로 바꾸고 `.appTextSize`·`.inheritsAppTextSize` 설명 추가
- Claude 디자인 캔버스 "AllEnds 디자인": 설정 탭(라이트·다크)에 글자 크기 4칸 세그먼트, 설정 칸 제목·세계 탭 나라 이름·나라 상황 본문 15px
