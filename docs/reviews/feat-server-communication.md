# 리뷰 결정 기록: feat/server-communication

계획: `docs/plans/2026-11-28-server-communication.md`

## 확정 결정

다음 리뷰는 이 결정을 기준으로 본다. 뒤집으려면 `번복 제안`으로 이유를 적는다.

| # | 결정 | 이유 |
|---|---|---|
| D1 | 200 응답의 도메인 매핑 실패는 `reportMappingFailure(operationID:)`(`errorType: "MappingError"`)로 보고한다. 어떤 값이 틀렸는지는 담지 않는다 | 서버 로그에는 200 으로 남아 앱만 안다. 원인은 같은 응답을 다시 받아 확인한다 |
| D2 | 서버 5xx 는 보고하지 않고 `.unavailable`. 아는 4xx 코드는 해당 case(보고 안 함), 그 밖의 거절은 `reportUnexpectedServerResponse` 후 `.invalidData` | 5xx 는 서버 로그에 남는다. 예상 밖 4xx 는 앱이 요청을 잘못 만든 것이다 |
| D3 | 공지 하나의 주소를 해석하지 못하면 그 공지만 빼고(매핑 실패로 보고) 나머지 설정을 쓴다. 업데이트 정책의 버전·주소가 틀리면 설정 전체가 `.invalidData` 다 | 공지 하나 때문에 강제 업데이트 정책을 잃지 않게 한다. 정책 자체가 틀리면 쓸 값이 없다 |
| D4 | 저장본 DTO 의 비율(`Decimal`)은 문자열(`Decimal.description`)로 저장하고 `ServerValueParser.decimal` 로 읽는다 | JSON 숫자로 저장하면 `Double` 을 거쳐 읽는 OS 버전이 있어 값이 흔들린다. 배포 전이라 키 버전은 올리지 않았다 |
| D5 | `SnapshotCleaner` 는 읽기 실패(I/O)인 저장본은 지우지 않고 두며, 형식을 해석할 수 없는 저장본과 날짜를 해석할 수 없는 `today_` 키는 지운다 | 읽기 실패는 일시적일 수 있다. 해석 실패는 다시 읽어도 같다 |
| D6 | `DailyContentPreparer` 는 정리를 네트워크보다 **먼저** 한 번만 한다(계획의 "마지막에 정리"를 바꿈) | 네트워크를 기다리는 동안이나 그 사이 앱이 정지돼도 어제보다 오래된 Joshua Project 수치를 읽지 않게 한다. 새로 받은 저장본은 오늘 날짜라 뒤에서 다시 정리할 것이 없다 |
| D7 | 활성화 실행은 `AppActivationRefresher` 가 맡고, 첫 실행과 `.background` 에서 돌아온 `.active` 에서만 실행한다(계획의 "`.active` 마다"를 바꿈). 테스트 호스트(`FirebaseBootstrap.Decision.skipTests`)에서는 실행하지 않는다 | `.inactive` 를 잠깐 거치는 알림 센터·권한 알림·Face ID 마다 스냅샷 쓰기와 정리가 다시 돌지 않게 한다. 단위 테스트가 실제 서버를 부르지 않게 한다 |
| D8 | 광둥어(`yue`)는 중국어와 같이 스크립트·지역으로 간체·번체를 고른다 | 앱에 광둥어가 없고, 한자 표기가 같은 쪽이 영어보다 낫다 |
| D9 | `FileSnapshotStore` 는 단위 테스트하지 않는다 | 테스트 규약이 디스크 의존을 막는다. 얇은 어댑터라 README 에 이유를 적었다 |
| D10 | 파일 이름이 될 수 없는 iso2 는 저장본을 읽지도 쓰지도 않고(서버 요청은 그대로) 결과만 돌려준다 | `FileSnapshotStore` 의 `preconditionFailure` 를 막는다. iso2 형식 검증은 딥링크 작업이 맡는다 |
| D11 | `AppActivationRefresher.lastRefresh` 는 테스트가 실행 끝을 기다리는 용도로만 `private(set)` 으로 연다. 운영 코드는 결과를 기다리지 않는다 | 시간 대기 없이 비동기 실행을 확인하는 가장 작은 표면이다 |
| D12 | `SnapshotCleaner` 의 읽기→삭제 경합은 피처가 저장본을 쓰기 시작할 때 고친다(`docs/deferred-fixes.md`) | 지금은 정리 중 같은 키를 쓰는 곳이 없어 실패 시나리오가 없다 |

## 라운드 이력

### 1라운드

- 리뷰 기준 스냅샷: `3ad14649d8fcd28dfad73a190cd33f651f3c7221`
- 처리(사용자 요청: 전부 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R1-1 | 반영 | 4개 Repository 의 200 매핑 실패를 `reportMappingFailure` 로 보고(D1). 테스트 4개 |
| R1-2 | 반영 | 잘못된 iso2 로 `cachedDetail`(저장소 접근 없음)·`refreshDetail`(저장 안 함) 테스트 |
| R1-3 | 반영 | 오늘·내일이 같은 나라면 상세를 한 번만 받는 테스트 |
| R1-4 | 반영 | config 의 예상 밖 4xx, 저장본 버전 해석 실패, 닫은 공지 id 해석 실패 테스트 |
| R1-5 | 반영 | `today_garbage` 키 삭제 테스트 |
| R1-6 | 반영 | 잘못된 공지만 빼고 보고(D3). 테스트 2개 |
| R1-7 | 반영 | 읽기 실패 저장본은 두기(D5). 테스트 1개 |
| R1-8 | 반영 | 정리를 네트워크 앞으로 옮김(D6). 정리 시점 테스트 1개 |
| R1-9 | 반영 | 백그라운드 복귀·첫 실행만 실행(D7) |
| R1-10 | 반영 | 비율을 문자열로 저장(D4). 정확한 왕복·해석 실패 테스트 |
| R1-11 | 반영 | `yue-Hant-HK`·`yue-Hans-CN` 처리(D8). 테스트 2개 |
| R1-12 | 반영 | `AppActivationRefresher` 로 분리하고 단계 전환 테스트 5개. 반영 중 앱 테스트 호스트도 실행되는 것을 막음(D7) |

### 2라운드

- 리뷰 기준 스냅샷: `162cbe2dfad519c6c50a01e693ac6085777ebd03`
- 처리(사용자 요청: 전부 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R2-1 | 반영 | 정책 버전 해석 실패 테스트에 `MappingError` 보고 확인을 더함(D1) |
| R2-2 | 반영 | 나라 상세 저장본의 종교 비율 문자열 해석 실패 → `nil`·보고 테스트 |
| R2-3 | 반영 | 오늘 매핑 실패 테스트가 `.invalidData` 를 던지는지도 확인 |
| R2-4 | 반영 | `lastRefresh` 를 테스트 전용이라고 주석에 밝힘(D11) |
| R2-5 | 반영 | 정리·저장 경합을 `docs/deferred-fixes.md` "저장본 정리"에 적음. 코드는 바꾸지 않음(D6 유지, D12) |

### 3라운드

- 리뷰 기준 스냅샷: `eae6f26e0f6b947d97dfeeaf5e037bbcb3739276`
- 처리(사용자 요청: 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R3-1 | 반영 | `detailSnapshotJSON` 이 치환 전에 대상 문자열이 있는지 `#require` 로 확인한다. 픽스처가 바뀌면 원인을 바로 알린다 |
