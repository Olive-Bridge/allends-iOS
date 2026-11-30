# Networking

AllEnds 서버의 공개 API 명세(`OpenAPI/openapi.yaml`)에서 생성한 클라이언트와, 그 위에서 재시도·로그를 처리하는 미들웨어를 제공한다.

## 특징

- **명세 주도**: 명세는 서버 코드에서 뽑고(`Scripts/openapi-sync.sh`), 스크립트로 `APIProtocol`, 요청·응답 타입을 만든다. 서버와 코드가 어긋나면 컴파일 단계에서 드러난다.
- **인증 없음**: 앱이 쓰는 공개 API 는 인증이 없다(기획서 "서버와 데이터 구조"). 관리자 API 는 명세에서 빼서 앱 번들에 싣지 않는다.
- **재시도**: 멱등 요청(GET/HEAD/PUT/DELETE)은 연결 끊김·호스트 연결 실패·502/503 에서 최대 2회(0.5초, 1초 뒤) 다시 보낸다. 타임아웃과 504, 취소는 다시 보내지 않는다.
- **request ID**: 모든 요청에 `X-Request-ID` 헤더(UUID)가 붙고 요청 로그에 `rid=<id>` 로 찍힌다. 지금 서버는 이 헤더를 기록하지 않아 앱 로그 안에서만 요청을 구분한다.
- **안전한 로그**: `os.Logger` 로 method, path(쿼리 제외), status, 소요 시간, request ID 만 남긴다. 그 밖의 헤더·바디는 남기지 않는다.

## 구성

| 위치 | 내용 |
|---|---|
| `OpenAPI/openapi.yaml` | 공개 API 명세. `Scripts/openapi-sync.sh` 가 만든다. 손으로 고치지 않는다 |
| `OpenAPI/openapi-generator-config.yaml` | 생성기 설정 |
| `Sources/Generated/` | 생성물(`APIProtocol`, `Client`, `Components`, `Operations`). 손으로 고치지 않는다 |
| `Sources/APIClientFactory.swift` | 클라이언트 조립. App 만 호출한다 |
| `Sources/NetworkDefaults.swift` | 타임아웃, 재시도 횟수 등 기본값 |
| `Sources/Middleware/` | `RequestIDMiddleware`, `LoggingMiddleware`, `RetryMiddleware` |
| `Sources/Diagnostics/` | `NetworkFailure`(에러 요약과 보고 대상 판정), `NetworkActivityObserving`, `NetworkRequestRecord`(요청 요약 알림). 진단 전체 구조는 [`Modules/Core/Diagnostics/README.md`](../Diagnostics/README.md) |
| `Testing/Sources/` | `RecordingNetworkActivityObserver` (테스트용) |

의존 방향: App → Data → Networking. Data 는 `APIProtocol` 에만 의존하고, Feature 는 이 모듈을 모른다.

## 공개 API

| operationId | 경로 | 내용 |
|---|---|---|
| `getToday` | `GET /v1/today?date=` | 그 날짜(기기 현지 날짜)의 나라 |
| `listCountries` | `GET /v1/countries` | 197개국 목록과 대륙 |
| `getCountry` | `GET /v1/countries/{iso2}?lang=` | 나라 상세(수치, 종교, 본문·기도제목, 사진, 지도) |
| `getWorld` | `GET /v1/world` | 세계 현황 |
| `getConfig` | `GET /v1/config?platform=ios&lang=` | 업데이트 정책과 공지(원격 설정) |
| `getHealth` | `GET /v1/health` | 서버 상태 |
| `createReport` | `POST /v1/reports` | 오류 신고 보내기(멱등이 아니라 재시도하지 않는다) |

오류는 모두 `default` 응답의 `ErrorResponse`(`{"error": {"code", "message"}}`)로 온다. 코드 목록은 기획서 "API 명세"에 있다.

## 사용법

### 조립 (App)

세션은 앱 수명 동안 하나만 만들어 둔다. `AppContainer` 가 이미 조립해 `apiClient` 로 들고 있다.

```swift
let session = APIClientFactory.makeSession()
let client = APIClientFactory.make(
    baseURL: configuration.apiBaseURL,
    session: session,
    logSubsystem: bundleIdentifier,
    activityObserver: breadcrumbAdapter    // 요청이 끝날 때마다 요약을 받는다
)
```

### 호출 (Data)

생성된 메서드는 응답 상태별 case 를 가진 `Output` 을 돌려준다. 생성 타입은 Data 안에서 도메인 모델로 바꾸고 위로 올리지 않는다.

```swift
let output = try await client.getCountry(
    path: .init(iso2: "KR"),
    query: .init(lang: .init(language))      // AppLanguage → Components.Schemas.Lang (Data 에 있다)
)
switch output {
case let .ok(ok):
    let detail = try ok.body.json            // Components.Schemas.CountryDetailResponse
case let .default(statusCode, error):
    // error.body.json.error.code 예: COUNTRY_NOT_FOUND
}
```

호출이 던지는 에러는 `ClientError` 이고, 원래 원인(`URLError`, 디코딩 실패 등)은 `underlyingError` 에 들어 있다.

### 서버 API 가 바뀌었을 때

1. 서버 저장소(`../Server`)를 최신으로 받고 저장소 루트에서 명세를 다시 뽑는다.

   ```bash
   Scripts/openapi-sync.sh
   ```

   공개 경로가 늘었으면 스크립트가 멈춘다. 스크립트 안의 `OPERATION_IDS` 에 짧은 이름을 더하고 다시 돌린다.

   서버의 nullable 필드(OpenAPI 3.1 `anyOf: [X, {type: null}]`)는 스크립트가 `X` 로 바꾸고 `required` 에서 뺀다.
   생성기(1.13.1)가 `type: null` 을 지원하지 않아 그대로 두면 그 필드를 빼고 만들기 때문이다. 생성 코드에서는 옵셔널이고,
   `null` 과 빠진 키를 모두 `nil` 로 읽는다.

2. Swift 클라이언트를 다시 만든다.

   ```bash
   Scripts/openapi-generate.sh
   ```

   생성기가 지원하지 않는 스키마 경고(`is not supported`)를 내면 필드가 조용히 빠지므로 스크립트가 멈춘다.
   명세를 바꾸는 규칙을 `Scripts/openapi-sync.sh` 에 더해 해결한다.

3. 생성 파일이 새로 생겼으면 프로젝트를 다시 만든다.

   ```bash
   mise exec -- tuist generate --no-open
   ```

4. Data 에 매핑(`Components.Schemas.<Name>+Domain.swift`)과 Repository 호출을 추가한다.
5. 명세와 `Sources/Generated/` 를 함께 커밋한다.

커밋된 생성물이 명세와 같은지는 다음 명령으로 확인한다. 다르면 exit 1 로 끝난다(CI 도 같은 검사를 한다).

```bash
Scripts/openapi-generate.sh --check
```

생성기 버전은 `mise.toml` 에 고정되어 있다. `mise install` 로 설치한다.

### 테스트

- Repository 테스트는 `APIProtocol` 을 채택한 스텁을 테스트 파일 안에 두고, 원하는 `Output` 을 돌려준다.
  쓰지 않는 operation 은 `Issue.record` 후 에러를 던지게 둔다.
- 요청 요약 알림을 확인하려면 `NetworkingTesting` 의 `RecordingNetworkActivityObserver` 를 쓴다. `records` 에 받은 순서대로 쌓인다.

## 동작 세부

### 미들웨어 순서

`RequestID → Logging → Retry → transport` 순서다. 배열 앞쪽이 바깥쪽이다.

- RequestID 가 가장 바깥이라 Logging 이 ID 를 보고, 재시도는 같은 ID 를 공유한다. 응답 헤더에도 같은 값을 넣는다(호출부가 `ClientError.response` 에서 읽는다). 이 값은 서버가 돌려준 것이 아니다.
- Logging 이 RequestID 바로 안쪽이라 재시도를 포함한 전체 소요 시간이 한 줄로 남는다. 로그를 남긴 뒤 `NetworkActivityObserving.requestFinished(_:)` 를 동기로 부른다(성공, 실패 모두).

### 세션 설정 (`NetworkDefaults`)

| 항목 | 값 | 의미 |
|---|---|---|
| 요청 타임아웃 | 15초 | 데이터가 오가지 않은 채 기다리는 최대 시간 |
| 리소스 타임아웃 | 30초 | 요청 하나의 전체 시간 상한 |
| `waitsForConnectivity` | `false` | 오프라인이면 기다리지 않고 바로 실패 |
| 재시도 | 2회, 0.5초부터 2배 | 멱등 요청만 |
| `urlCache` | 메모리 4 MiB, 디스크 0 | 정책은 `.useProtocolCachePolicy`(서버 `Cache-Control` 을 따름) |

화면에서 기다리는 요청을 기준으로 한 값이다. 연결을 기다려야 하는 백그라운드 작업(예: 며칠 치 미리 받기)이 생기면 그 작업용 세션을 따로 만든다.

날짜(`format: date-time`)는 `FlexibleISO8601DateTranscoder` 로 읽는다. 서버는 마이크로초를 붙이고 소수 초가 0 이면 빼는데,
런타임 기본 변환기는 소수 초를 읽지 못해 응답 전체가 디코딩에 실패한다. `APIClientFactory` 가 `Configuration(dateTranscoder:)` 로 넘긴다.

URLCache 는 디스크에 쓰지 않는다. 나라 상세·세계 현황에는 Joshua Project 수치가 담겨 있고, 약관상 기기에 며칠 치만 둔다.
디스크 캐시는 언제 지워질지 앱이 정할 수 없다. 오프라인 대비와 "먼저 보여 주기"는 Data 가 직접 저장하는 스냅샷(Persistence 의
`FileSnapshotStore`)이 맡고, 스냅샷은 `DailyContentPreparer` 가 어제보다 오래된 것을 지운다. `.returnCacheDataElseLoad` 는 재검증하지 않으므로 쓰지 않는다.

## 주의

- `OpenAPI/openapi.yaml` 과 `Sources/Generated/*.generated.swift` 는 손으로 고치지 않는다. 생성물은 lint/format 대상에서도 빠져 있다.
- 로그에 헤더, 바디, 쿼리 문자열을 남기지 않는다.
- Joshua Project 수치는 기기에 오래 두지 않는다(이용 조건). Data 의 `SnapshotCleaner` 가 어제보다 앞서 저장한 국가 상세·세계 현황 저장본을 지운다(기획서 "앱의 데이터 받기").
