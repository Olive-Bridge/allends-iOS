# 리뷰 결정 기록: feat/prayer-records

계획: `docs/plans/2026-11-29-feature-implementation.md` 의 PR C(C1~C5, B7 포함). 샘플 정리 시점은 `feat-data-binding.md` 의 D1 을 따른다.

## 확정 결정

다음 리뷰는 이 결정을 기준으로 본다. 뒤집으려면 `번복 제안`으로 이유를 적는다.

| # | 결정 | 이유 |
|---|---|---|
| D1 | 샘플 정리(C5)는 후보 (가) `#if DEBUG` 로 한다. Domain 샘플·`SampleDate`·샘플을 쓰는 `#Preview`·데모 사용부를 감싼다 | 모듈 본체에 `DomainTesting` 의존을 넣지 않는다. Release 앱 심볼에 샘플이 남지 않는다(`nm` 확인) |
| D2 | 국가 상세는 앱 활성화(`scenePhase == .active`)와 자정 알림에서 `refreshDeviceState()` 로 기도·고정 여부만 다시 읽는다. 서버는 부르지 않는다 | 다음 날 같은 화면에서 다시 기도할 수 있어야 한다. 서버 재요청 규칙(data-binding D3)과 섞지 않는다 |
| D3 | 나의 기도 두 화면은 나타날 때·앱 활성화·자정 알림에서 `load()` 를 부른다. 계산은 `PrayerRecordsReader` 하나에 모은다(분모 규칙 포함) | 최근 7일 칸이 하루 밀리지 않게 한다. 서버를 부르지 않으므로 전체 `load()` 를 불러도 된다. 같은 계산을 두 VM 이 따로 두지 않는다 |
| D4 | 오늘 탭의 기도는 보이는 날짜(`.loaded(_, date)`)로 남기고, 보이는 날짜가 오늘이 아니면 남기지 않는다. 기도 여부도 보이는 날짜로 읽는다. 화면은 기도한 상태가 됐을 때만 VoiceOver 로 알린다 | 캡슐 날짜와 기록이 늘 같다. 자정 직후 틈에 어제의 나라가 오늘 날짜로 남지 않는다. 곧 자정 알림으로 다시 읽는다 |
| D5 | `LocalPrayerRecordRepository` 는 한 번 해석한 기록을 락 안에 두고 다시 해석하지 않는다. 쓸 때 함께 바꾸고, 해석하지 못한 값은 두지 않는다 | VM 생성자가 동기로 읽어 컨테이너가 VM 을 다시 만들 때마다 UserDefaults 를 디코딩하지 않게 한다. 이 키는 이 저장소만 쓴다 |
| D6 | `.saveFailed` 분기 테스트는 두지 않는다 | 지금 `KeyValueStore` 는 인코딩 실패로만 이 분기에 오고 `PrayerRecordSnapshot` 은 인코딩에 실패하지 않는다. 쓰기 실패를 내는 저장소 대역이 생기면 더한다 |
| D7 | 앱 활성화·자정에 다시 읽는 시점은 DesignSystem 의 `onDeviceDayRefresh` 수정자 하나로 건다(오늘·국가 상세·나의 기도 두 화면). 나타날 때의 읽기는 각 화면의 `.task` 에 둔다 | 네 화면이 같은 코드를 따로 두면 시점을 더할 때(예: 시간대 변경) 한 곳을 빠뜨린다. 오늘 탭·국가 상세는 언어가 바뀔 때도 읽어 `.task(id:)` 를 따로 쓴다 |

## 라운드 이력

### 1라운드

- 리뷰 기준 스냅샷: `76e0a2a0faf7288acae4f2e710bfe4de3e053185`
- 처리(사용자 요청: 전부 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R1-1 | 반영 | `refreshDeviceState()` 를 열고 활성화·자정 알림에 걸었다(D2). 다음 날 다시 기도할 수 있는지 VM 테스트 추가 |
| R1-2 | 반영 | `MyPrayerView`·`PrayedCountriesView` 가 활성화·자정 알림에서 `load()` 를 부른다(D3) |
| R1-3 | 반영 | `load_emptyCachedCountries_usesCatalogCount` 추가 |
| R1-4 | 반영 | 보이는 날짜로 기도를 남기고 날짜가 지났으면 남기지 않는다(D4). 테스트 추가 |
| R1-5 | 보류 | 지금 구성으로는 닿지 않는 분기라 테스트를 만들 수 없다(D6) |
| R1-6 | 반영 | 나라를 보이기 전 `pray()` 가 아무것도 남기지 않는 테스트 추가 |
| R1-7 | 반영 | 저장소가 해석한 기록을 두어 생성자의 동기 읽기를 가볍게 했다(D5). 캐시·실패 후 재읽기 테스트 2개 추가 |
| R1-8 | 반영 | `AllCountryCount` 를 `PrayerRecordsReader` 로 바꾸고 두 VM 이 함께 쓴다(D3) |
| R1-9 | 반영 | `PrayedCountriesViewModelTests` 스위트로 나눴다 |
| R1-10 | 반영 | `font-subset.sh` 를 돌렸다. `NotoSerifKR-Bold.otf` 가 바뀌었다 |

### 2라운드

- 리뷰 기준 스냅샷: `b13ffcf7abdb4c624bc60b39b09a3af81ee2c905`
- 처리(사용자 요청: 전부 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R2-1 | 반영 | `TodayViewModel` 타입 문서와 `isPrayed` 문서를 "보이는 날짜"로 고쳤다(D4) |
| R2-2 | 반영 | `updateDeviceState()` 를 없애고 `refreshDeviceState()` 하나로 부른다 |
| R2-3 | 반영 | `PrayerRecordsReader.Result` 를 `Output` 으로 바꿔 `Swift.Result` 를 가리지 않는다 |
| R2-4 | 반영 | `DeviceDayRefreshModifier`(`onDeviceDayRefresh`)를 DesignSystem 에 두고 네 화면이 쓴다(D7) |

### 3라운드

- 리뷰 기준 스냅샷: `5336735bd4e6374e131cb49c0141f061e1e63380`
- 처리(사용자 요청: 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R3-1 | 반영 | 오늘 탭의 `.onDeviceDayRefresh` 위에 다른 세 화면처럼 이유 주석을 더했다 |
