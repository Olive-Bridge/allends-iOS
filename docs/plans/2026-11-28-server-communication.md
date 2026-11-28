# 서버 통신 계층 (데이터 받기, 기기 저장, Remote config, 앱 언어)

## 목표

- Domain 에 오늘의 나라·나라 목록·나라 상세·세계 현황·앱 설정(Remote config)·앱 언어의 모델과 Repository 프로토콜이 있고,
  Data 가 생성 클라이언트(`any APIProtocol`)와 새 `Persistence` 모듈로 구현한다.
- "앱의 데이터 받기"(기획서 "정한 것"): 각 Repository 는 **저장된 값을 먼저 돌려주는 메서드**와 **서버에서 새로 받아 저장하는 메서드**를
  따로 가진다. 서버가 실패해도 저장된 값이 있으면 화면이 그 값을 쓸 수 있다.
- 오늘의 나라를 받을 때 **내일 하루치**(나라 코드 + 그 나라 상세)도 받아 둔다. 내일이 서버 허용 범위 밖(400 `DATE_OUT_OF_RANGE`)이면 조용히 건너뛴다.
- Joshua Project 수치가 담긴 저장본(나라 상세, 세계 현황)은 어제보다 오래된 것을 지운다. API 세션의 URLCache 는 디스크에 쓰지 않는다.
- `GET /v1/config` 를 받아 업데이트 요구(없음·권장·강제)와 지금 보일 공지를 도메인 값으로 준다. 닫은 공지 id 를 기억한다. 마지막 설정을 저장해 오프라인 실행에도 강제 업데이트가 유지된다.
- 앱 언어를 읽고 바꾸는 곳이 하나(`AppLanguageRepository`)다. 저장된 값이 없으면 기기 선호 언어로 정하고, 7개에 없으면 영어다.
- App 이 위 구현을 조립하고, 앱이 활성화될 때 설정 받기와 하루치 준비를 뒤에서 실행한다.
- `./.claude/scripts/xcbuild.sh build`, `./.claude/scripts/xcbuild.sh test` 가 통과한다.

## 범위 밖

- 화면(UI)과 뷰모델: 오늘·세계·나라 상세 화면, 강제 업데이트 화면, 공지 표시, 설정 탭의 언어 선택 UI.
- 이미지 로더(사진·지도, 2x/3x, 템플릿 렌더링). 화면 구현 때 한다.
- 앱 안에서 언어를 바꿨을 때 **화면 문구**(`Localizable.xcstrings`) 를 바꾸는 일. 이번에는 서버 요청 `lang` 과 캐시 키에 쓰는 값만 다룬다.
- 푸시: 토픽 `emergency_<lang>` 구독, `PushPayload` 를 서버 형식으로 고치기, swizzling 끄기(`docs/deferred-fixes.md` "푸시"). 언어 값이 생기므로 다음 작업에서 이 Repository 를 쓴다.
- 딥링크 iso2 검증(`docs/deferred-fixes.md` "딥링크"), 서체 `SerifScript` 연결.
- 백그라운드 갱신(`BGAppRefreshTask`), `NWPathMonitor`.
- ETag 조건부 요청(`If-None-Match`)과 명세에 304 추가.
- 템플릿 2군(CI·Tuist·도구) 가져오기: 별도 세션이 `claude/template-tooling-sync-*` 브랜치에서 한다.
- 템플릿 Persistence 의 SwiftData 부분(`LocalDatabase`, `SwiftDataItemCache`, 스키마), 데모 앱.

## 전제

구현 세션은 이 문서만 읽는다.

### 버전·의존성

- iOS 17.0(`Tuist/ProjectDescriptionHelpers/AppConstants.swift`), Swift 6.0 언어 모드. 새 외부 패키지는 없다.
- Domain·Data·Networking·새 Persistence 는 기본 비격리(`isMainActorByDefault` 를 켜지 않는다). `AppContainer` 는 `@MainActor`.
- 외부 패키지: swift-openapi-runtime 1.12.1+, swift-openapi-urlsession 1.3.1+, swift-http-types 1.8.0+, firebase-ios-sdk 12.19.2+.

### 지금 코드

- 생성 클라이언트: `Modules/Core/Networking/Sources/APIClientFactory.swift:12-42`. 미들웨어 RequestID → Logging → Retry(멱등 요청, 502/503·연결 끊김, 최대 2회). `NetworkDefaults.swift` 에 타임아웃 15/30초, `waitsForConnectivity = false`.
- 조립: `App/Sources/DI/AppContainer.swift:33-65`. `session`(앱 수명 하나), `apiClient`, `diagnosticReporter`, `eventTracker`, `featureFlags`. 51줄 주석이 `/v1/config` 연결을 기능 구현 때 만든다고 적어 두었다.
- Domain 에는 `AppLanguage`(`Modules/Core/Domain/Sources/AppLanguage.swift`, `fallback = .english`)만, Data 에는 `Components.Schemas.Lang+Domain.swift` 만 있다.
- Data 의존: `Modules/Core/Data/Project.swift` (domain, diagnostics, networking). 테스트 의존: domain, networking.
- 모듈 규칙: `Tuist/ProjectDescriptionHelpers/Module.swift`. `Module.all`(141줄, 마커 주석 위에 추가), `mayDepend(on:)`(197줄). `(.data, .domain/.diagnostics/.networking)` 만 허용. 새 모듈은 `Scripts/new-module.sh core Persistence --testing` 로 만든다(템플릿 scaffold + 등록부 추가). `App/Project.swift` 연결은 직접 한다.
- 진단: `DiagnosticReporting.report(_ failure: DiagnosticFailure)`(Diagnostics). `DiagnosticFailure(operationID:errorType:errorCode:summary:requestID:)`. 테스트 대역 `SpyDiagnosticReporter`(DiagnosticsTesting).
- `NetworkFailure.describe(_:)` 와 `isReportable`(`Modules/Core/Networking/Sources/Diagnostics/NetworkFailure.swift:36,75`). 취소·오프라인은 보고하지 않는다.
- `App/Resources/PrivacyInfo.xcprivacy` 에 UserDefaults 카테고리가 이미 선언돼 있다. 사유 코드가 `CA92.1` 인지 구현 중 확인.

### 생성 클라이언트 사실

- operation: `getToday(query.date: String)`, `listCountries`, `getCountry(path.iso2, query.lang: Lang)`, `getWorld`, `getConfig(query.platform: Platform, query.lang: Lang)`, `getHealth`.
- 응답 `Output` 은 `.ok(...)` 와 `` .`default`(statusCode:, Components.Responses._Error) `` 두 가지다(`Types+Operations.generated.swift`). 서버 에러 본문은 `{"error":{"code","message"}}`.
- 키 매핑은 생성 코드의 `CodingKeys` 가 한다(`case writtenOn = "written_on"`). 기획서의 `.convertFromSnakeCase` 는 쓰지 않는다.
- `format: date` 는 `String`(예: `writtenOn`, `TodayResponse.date`), `format: date-time` 은 `Foundation.Date`(`startsAt`, `fetchedAt`).
- **비율은 문자열이다**: `PartOfTotal.pct`, `ReligionShareOut.pct`, `WorldResponse.christianPct` 가 `string`(서버 Decimal). Domain 에서는 `Decimal` 로 바꾼다(`Decimal(string:locale:)` 에 POSIX 로케일). 해석 실패는 `.invalidData`.
- `Religion` enum 에 `unknown` 이 있다(기획서 키 목록에는 없다). `MapOut.base`/`highlight` 는 `[String: String]`(키 `"2x"`, `"3x"`).
- `TodayResponse`: `date`, `iso2`, `cycleNo: Int?`, `isOverride`. `CountryDetailResponse`: `stats`·`content`·`photo` 가 nullable, `content.lang` 은 실제 언어(없으면 영어로 대체됨).
- `ConfigResponse`: `update: UpdatePolicyOut?`(`minVersion`, `latestVersion`, `storeUrl`), `notices: [NoticeOut]`(`id: Int`, `title`, `body`, `url?`, `dismissible`, `startsAt`, `endsAt?`).

### 서버 사실(`../Server`)

- `/v1/today`: UTC 오늘 ±`allowed_date_skew_days`(기본 1, `app/core/config.py:58`) 밖이면 400 `DATE_OUT_OF_RANGE`. 형식이 틀리면 400 `VALIDATION_FAILED`. 순환 전 404 `ROTATION_NOT_STARTED`, 준비 안 됨 503 `ROTATION_NOT_READY`.
- 다른 파라미터 오류는 422 `VALIDATION_FAILED`, 없는 나라 404 `COUNTRY_NOT_FOUND`, 세계 현황 캐시도 없을 때 503 `UPSTREAM_UNAVAILABLE`.
- 공개 응답은 `Cache-Control: public, max-age=N` + `ETag`. today 3600, countries/country/world 86400, config 300(공지 시각에 맞춰 짧아짐), 장애 시 300.
- 기기 현지 날짜가 UTC+14·UTC-12 지역이면 현지 "내일"이 범위 밖일 수 있다. 정상 흐름으로 다룬다.

### 플랫폼 함정

- `.returnCacheDataElseLoad` 는 재검증하지 않는다. 쓰지 않는다. "먼저 보여 주기"는 URLCache 가 아니라 직접 저장한 스냅샷으로 한다(시스템이 Caches 를 비울 수 있고, 오래됐는지 판단하기 어렵다).
- 스냅샷은 `Application Support/<번들 하위 폴더>` 에 두고 `URLResourceValues.isExcludedFromBackup = true`(iOS 8). Caches 에 두지 않는다.
- 파일 수정 시각(`attributesOfItem` 의 날짜)은 Required Reason API(`C617.1`)라 쓰지 않는다. 저장 날짜는 스냅샷 안에 담는다.
- `UserDefaults` 는 `Sendable` 이 아니다. 템플릿처럼 `suiteName` 만 보관하고 호출마다 얻는다.
- urlsession 1.3.1 에는 요청별 cachePolicy override 가 없다. 세션 단위로만 정한다.

## 결정 사항

| 결정 | 선택 | 이유 |
|---|---|---|
| 미리 받기 | 오늘 + 내일 하루치(나라 코드와 그 나라 상세). 내일이 400 `DATE_OUT_OF_RANGE` 면 건너뜀 | 서버가 ±1일만 받는다. 서버는 바꾸지 않는다(사용자 결정, 2026-11-28) |
| 저장 위치 | 새 Core 모듈 `Persistence` (템플릿 `kyhlsd/Tuist-Template` 의 키-값 부분을 가져옴) | 닫은 공지 id, 앱 언어, 이후 기도 기록이 모두 기기 저장을 쓴다 |
| 날짜별 저장 형식 | 파일 JSON 스냅샷(`SnapshotStore` 프로토콜 + `FileSnapshotStore` actor). SwiftData 는 쓰지 않음 | 응답 하나를 통째로 저장·삭제하는 구조라 질의가 필요 없다. 스키마·마이그레이션 관리가 없다(사용자 결정) |
| 설정값 저장 | 템플릿의 `KeyValueStore`·`SettingKey`·`UserDefaultsKeyValueStore` | 이미 검증된 코드. JSON 인코딩·기본값 처리 포함 |
| Repository 모양 | 메서드 둘: `cached…()`(저장본, 서버 안 감) / `refresh…()`(서버 → 저장 → 반환) | 뷰모델이 순서를 정한다. AsyncStream 보다 수명·취소·테스트가 단순하다 |
| 저장본 봉투 | `Snapshot<Payload>`: `savedOn: LocalDate`, `payload`. Data 안의 `Codable` DTO 로 저장(생성 타입을 직접 저장하지 않음) | 지난 날짜 정리를 파일 시각 없이 한다. 생성 타입이 바뀌어도 저장 형식이 흔들리지 않는다 |
| Joshua Project 보관 | 나라 상세·세계 현황 스냅샷은 `savedOn` 이 어제보다 이전이면 삭제. 나라 목록·오늘 코드는 수치가 없어 유지(오늘 코드는 지난 날짜 삭제) | 기획서·약관: 기기에 며칠 치만 |
| URLCache | API 세션은 메모리 전용 `URLCache`(디스크 0). 정책은 `.useProtocolCachePolicy` 그대로 | JP 수치가 디스크에 남지 않는다. 오프라인 대비는 스냅샷이 맡는다 |
| 에러 | 기능별 도메인 에러: `TodayError`, `CountryError`, `WorldError`, `ConfigError`. 공통 case `unavailable`(네트워크·5xx), `invalidData`(해석 실패·4xx 예상 밖). `TodayError` 에 `dateOutOfRange`, `rotationNotStarted`, `CountryError` 에 `notFound` | 규약: 도메인별 Error. 화면이 구분해야 하는 것만 case 로 |
| 서버 실패 시 저장본 | `refresh…()` 는 저장본으로 대체하지 않고 에러를 던진다. 대체는 뷰모델이 `cached…()` 로 한다 | 템플릿 `CachedItemRepository` 와 달리 두 메서드로 나눴으므로 숨은 대체가 필요 없다 |
| 날짜 | Domain `LocalDate`(year, month, day, `yyyy-MM-dd` 문자열). 오늘은 `CurrentDateProviding`(Domain 프로토콜, App 이 `Date()`+`Calendar.current` 로 구현) | 시계에 기대지 않는 테스트(규약) |
| 하루치 준비 | Data `DailyContentPreparer`(Domain `DailyContentPreparing`): 오늘·내일 코드 → 두 나라 상세 → 정리 | App 이 활성화될 때 한 번 부른다. 화면은 결과를 기다리지 않는다 |
| 업데이트 비교 | Domain `AppVersion`(점으로 나눈 정수 비교) + `UpdatePolicy.requirement(for:) -> UpdateRequirement(.none/.recommended/.required)` | 기획서: 버전 비교는 앱이 한다 |
| 공지 | `ConfigRepository.visibleNotices(in:now:)` 가 닫은 id(`dismissible == true` 인 것만)를 거름. 닫은 id 는 `KeyValueStore` 에 `Set<Int>` | 기획서: dismissible false 는 기간 끝까지 보임 |
| 앱 언어 | Domain `AppLanguage.resolve(preferredLanguages:)`(순수 함수) + Data `LocalAppLanguageRepository`(저장된 선택 → 없으면 `Locale.preferredLanguages`) | 단일 출처. 언어 변경은 `setLanguage(_:)` 로 저장만 |

## 변경 계획

각 단계는 독립적으로 빌드·테스트가 통과하고 커밋 하나다. 작업 브랜치에서 한다(`main` 직접 커밋 금지).

### 0. 시작 전 확인

- 템플릿 2군 세션이 `Tuist/ProjectDescriptionHelpers/Module.swift`·`Project+Templates.swift`(자기 `*Testing` 자동 연결 제거, `5ab0ae8`)를 고친다.
  그 브랜치가 `main` 에 들어왔는지 먼저 확인하고, 들어왔으면 그 위에서 시작한다. 안 들어왔으면 사용자에게 순서를 묻는다.
  `testDependencies` 에 자기 `.testing(...)` 을 적어야 하는지는 그 결과에 따른다(구현 중 확인).

### 1. Persistence 모듈 (키-값 저장소)

- 파일: `Scripts/new-module.sh core Persistence --testing` 로 생성 → `Modules/Core/Persistence/{Project.swift,README.md,Sources,Testing,Tests}`
- 변경:
  - 템플릿(`kyhlsd/Tuist-Template` main)에서 그대로 옮긴다: `PersistenceError.swift`, `KeyValueStore.swift`, `SettingKey.swift`, `KeyValueStore+Codable.swift`, `UserDefaultsKeyValueStore.swift`,
    `Testing/Sources/InMemoryKeyValueStore.swift`, `Tests/KeyValueStoreCodableTests.swift`. 주석의 Auth·`KeychainTokenStore`·Item 언급은 지운다.
  - `Module.swift`: `mayDepend` 에 `(.data, .core("Persistence"))` 추가(등록은 스크립트가 함).
  - `Modules/Core/Data/Project.swift`: `dependencies` 에 `.module(.core("Persistence"))`, `testDependencies` 에 `.module(.core("Persistence"))`, `.testing(.core("Persistence"))`.
  - `App/Project.swift` 에 Persistence 연결.
- 검증: `tuist generate` 성공(규칙 위반 시 멈춤), `xcbuild.sh test -only-testing:PersistenceTests`.

### 2. Persistence: 파일 스냅샷 저장소

- 파일: `Modules/Core/Persistence/Sources/SnapshotStore.swift`, `FileSnapshotStore.swift`, `Testing/Sources/InMemorySnapshotStore.swift`, `Testing/Sources/FailingSnapshotStore.swift`, `Tests/FileSnapshotStoreTests.swift`
- 변경:
  - `public protocol SnapshotStore: Sendable` — `func data(for key: String) async throws(PersistenceError) -> Data?`, `func set(_ data: Data, for key: String) async throws(PersistenceError)`,
    `func remove(_ key: String) async throws(PersistenceError)`, `func keys(withPrefix prefix: String) async throws(PersistenceError) -> [String]`.
  - `public actor FileSnapshotStore`: `init(directory: URL)`. 첫 사용 때 폴더를 만들고 `isExcludedFromBackup` 을 켠다. 키는 파일 이름(허용 문자 `[A-Za-z0-9_-]`, 그 밖이면 `preconditionFailure` — 키는 Data 가 만든다). 쓰기는 `.atomic`.
    실패 매핑: 폴더 생성 실패 `.storeUnavailable`, 읽기·쓰기·삭제 실패 `.operationFailed`, 없는 파일 읽기는 `nil`, 없는 파일 삭제는 성공.
  - 기본 폴더는 App 이 정한다(`FileManager.default.url(for: .applicationSupportDirectory, ...)` + 상수 하위 폴더). 모듈은 경로를 모른다.
  - README 에 구성·동작 규칙을 템플릿 형식으로 쓴다.
- 검증: `FileSnapshotStoreTests` 는 테스트마다 `FileManager.default.temporaryDirectory` 아래 고유 폴더를 쓰고 지운다(디스크 의존 예외: 이 어댑터의 존재 이유가 디스크다. 이유를 테스트 파일 주석에 남긴다). 규약이 이를 막으면 `FileSnapshotStore` 테스트를 빼고 README 에 "얇은 어댑터라 단위 테스트하지 않음"을 적는다(템플릿 `UserDefaultsKeyValueStore` 와 같은 처리) — 구현 중 `.claude/rules/tests.md` 로 판단.

### 3. Data 공통: 보고·서버 에러 해석, API 세션 URLCache

- 파일: `Modules/Core/Data/Sources/DiagnosticReporting+NetworkFailure.swift`, `DiagnosticReporting+PersistenceError.swift`(템플릿에서 옮김), `ServerErrorCode.swift`, `Modules/Core/Networking/Sources/NetworkDefaults.swift`
- 변경:
  - `enum ServerErrorCode: String` — `DATE_OUT_OF_RANGE`, `VALIDATION_FAILED`, `ROTATION_NOT_STARTED`, `ROTATION_NOT_READY`, `COUNTRY_NOT_FOUND`, `UPSTREAM_UNAVAILABLE`, `INTERNAL_ERROR`. `Components.Responses._Error` 에서 코드를 꺼내는 internal 함수(모르는 코드는 `nil`).
  - 서버 에러(`default` 응답)는 보고하지 않는다(서버 로그가 있다). 5xx 는 `unavailable`, 4xx 중 아는 코드만 해당 case, 나머지는 `invalidData` + `reportNetworkFailure` 대신 `DiagnosticFailure` 로 보고(operationID, `errorType: "ServerError"`, `errorCode: statusCode`, summary 에 서버 코드) — 보고 여부는 "구현 중 확인"(예상 밖 4xx 만 보고).
  - `NetworkDefaults.makeSessionConfiguration()` 에 `urlCache = URLCache(memoryCapacity: <상수>, diskCapacity: 0)` . 상수는 `NetworkDefaults` 에 둔다(예: 4MB). 주석에 JP 보관 이유.
- 검증: `ServerErrorCodeTests`(코드 해석), `PersistenceFailureReportTests`(템플릿에서), `NetworkDefaults` 의 디스크 용량 0 테스트(Networking 에 기존 설정 테스트가 있으면 거기에).

### 4. Domain 기본 타입: 날짜·언어

- 파일: `Modules/Core/Domain/Sources/LocalDate.swift`, `CurrentDateProviding.swift`, `AppLanguage+Resolve.swift`, `AppLanguageRepository.swift`; `Modules/Core/Data/Sources/LocalAppLanguageRepository.swift`; Domain Testing `StubCurrentDateProvider`, `StubAppLanguageRepository`
- 변경:
  - `LocalDate: Hashable, Comparable, Codable, Sendable` — `year/month/day`, `init?(string:)`(`yyyy-MM-dd` 만), `var string`, `func adding(days:) -> LocalDate`(그레고리력 계산), `init(date: Date, calendar: Calendar)`. 형식 문자열은 `private enum` 상수.
  - `protocol CurrentDateProviding: Sendable { func today() -> LocalDate }`. App 구현 `SystemCurrentDateProvider`(App/Sources/DI) — 현지 달력·시간대.
  - `AppLanguage.resolve(preferredLanguages: [String]) -> AppLanguage`: 앞에서부터 BCP 47 태그를 본다. `zh-Hans*`/`zh-CN`/`zh-SG` → 간체, `zh-Hant*`/`zh-TW`/`zh-HK`/`zh-MO` → 번체, 그 외는 언어 부분(`pt-BR` → `pt`). 없으면 `fallback`. `Locale.Language` 로 스크립트·지역을 읽는다(iOS 16+).
  - `protocol AppLanguageRepository: Sendable { func currentLanguage() -> AppLanguage; func setLanguage(_:) }`. `LocalAppLanguageRepository(store: any KeyValueStore, preferredLanguages: @Sendable () -> [String], reporter:)`: 저장된 값 → 없으면 `resolve`. 저장 실패·해석 실패는 보고 후 기본 흐름(템플릿 `LocalSettingsRepository` 규칙).
- 검증: `LocalDateTests`(문자열 왕복, 잘못된 형식, 월말·윤년 `adding`), `AppLanguageResolveTests`(태그별), `LocalAppLanguageRepositoryTests`(저장값 우선, 없을 때 선호 언어, 해석 실패 보고).

### 4.5. 명세의 nullable 필드 살리기 (구현 중 추가, 사용자 승인 2026-11-28)

- 발견: swift-openapi-generator 1.13.1 은 OpenAPI 3.1 의 `anyOf: [X, {type: 'null'}]` 를 지원하지 않아 경고만 내고 그 필드를 **빼고** 생성한다.
  `CountryDetailResponse.stats/content/photo`, `ConfigResponse.update`, `NoticeOut.url/ends_at`, `TodayResponse.cycle_no`, `ContentOut.reviewed_on` 이 생성 코드에 없었다(위 "생성 클라이언트 사실"은 이 수정 뒤의 모습이다).
- 파일: `Scripts/openapi-sync.sh`, `Scripts/openapi-generate.sh`, `Modules/Core/Networking/OpenAPI/openapi.yaml`(스크립트 출력), `Modules/Core/Networking/Sources/Generated/*.generated.swift`(스크립트 출력), `Modules/Core/Networking/README.md`
- 변경:
  - sync: 모든 스키마의 속성 중 `anyOf` 가 `{type: 'null'}` 과 다른 하나로만 이뤄진 것을 그 하나로 바꾸고 부모의 `required` 에서 뺀다.
    생성기가 옵셔널로 만들고 `decodeIfPresent` 가 `null` 과 빠진 키를 모두 `nil` 로 읽는다. 서버는 바꾸지 않는다.
  - generate: 생성기 로그에 `is not supported` 가 있으면 실패한다(필드가 조용히 빠지는 것을 막는다).
- 검증: 생성기 경고 없음, 빌드, 기존 테스트.

### 5. Domain 모델과 매핑: 오늘·나라·세계

- 파일: Domain `TodayCountry.swift`, `CountrySummary.swift`, `CountryDetail.swift`(+ `CountryStats`, `ReligionShare`, `Religion`, `PartOfTotal`, `CountryContent`, `CountryPhoto`, `CountryMap`, `DataAttribution` 은 타입당 한 파일), `WorldStats.swift`, 각 `*Error.swift`;
  Data `Components.Schemas.<Name>+Domain.swift`
- 변경:
  - 매핑은 `throws(<기능>Error)` 로 `.invalidData` 를 던진다(날짜·비율·URL 해석 실패). `Religion` 은 `unknown` 을 포함해 `switch` 로 빠짐없이 나열(`Lang` 매핑 방식).
  - `CountryMap` 은 `base`/`highlight` 각각 `[ImageScale: URL]`(`enum ImageScale { x2, x3 }`). 모르는 키는 무시.
  - `CountryContent.language` 는 응답의 `content.lang` 을 `AppLanguage(rawValue:)` 로(요청과 다를 수 있음).
- 검증: 매핑 테스트 — 정상, 비율 문자열 해석 실패, nullable(`stats`·`content`·`photo` nil), 모르는 지도 키.

### 6. Repository: 오늘·나라·세계 (저장본 + 서버)

- 파일: Domain `TodayRepository.swift`, `CountryRepository.swift`, `WorldRepository.swift`; Data `RemoteTodayRepository.swift` 등 + `SnapshotKey.swift`(키 이름 `private` 상수 모음) + 저장 DTO(`TodayCountrySnapshot` 등, `Codable`);
  DomainTesting 스텁
- 변경(프로토콜):
  - `TodayRepository`: `cachedCountry(on: LocalDate) async -> TodayCountry?`, `refreshCountry(on: LocalDate) async throws(TodayError) -> TodayCountry`.
  - `CountryRepository`: `cachedCountries() async -> [CountrySummary]?`, `refreshCountries() async throws(CountryError) -> [CountrySummary]`,
    `cachedDetail(iso2: String, language: AppLanguage) async -> CountryDetail?`, `refreshDetail(iso2:language:) async throws(CountryError) -> CountryDetail`.
  - `WorldRepository`: `cachedStats() async -> WorldStats?`, `refreshStats() async throws(WorldError) -> WorldStats`.
- 동작:
  - `refresh…` 는 성공하면 `Snapshot(savedOn: dateProvider.today(), payload:)` 로 저장 후 반환. 저장 실패는 보고하고 결과는 그대로 반환.
  - 네트워크 에러(던진 에러)는 `reportNetworkFailure` 후 `.unavailable`. 취소(`Task.isCancelled`/`CancellationError`)는 보고하지 않고 `.unavailable` 로 던진다(`NetworkFailure.isReportable` 이 취소를 거름).
  - `cached…` 는 읽기·해석 실패를 보고하고 `nil`.
  - 키: `today_<yyyy-MM-dd>`, `country-list`, `country_<ISO2>_<lang>`(lang 의 `-` 는 `_` 로), `world`.
  - iso2 는 받은 그대로 보낸다. 형식 검증·대문자 변환은 딥링크 작업(범위 밖)이 맡는다. 서버가 422 로 거절하면 `.invalidData`.
- 검증: Repository 마다 테스트 파일 안의 `APIProtocol` 스텁(쓰지 않는 operation 은 `Issue.record` 후 throw — 기존 패턴)과 `InMemorySnapshotStore`, `SpyDiagnosticReporter`, `StubCurrentDateProvider`.

### 7. 하루치 준비와 정리

- 파일: Domain `DailyContentPreparing.swift`; Data `DailyContentPreparer.swift`, `SnapshotCleaner.swift`(internal)
- 변경:
  - `prepare(language: AppLanguage) async`: 오늘 `refreshCountry(on: today)` → 내일 `refreshCountry(on: today + 1)`(`.dateOutOfRange` 면 건너뜀, 이유 주석) → 받은 나라마다 `refreshDetail(iso2:language:)` → 정리. 각 단계 실패는 다음 단계를 막지 않는다(오늘이 실패해도 정리는 한다). 실패는 Repository 가 이미 보고했으므로 여기서는 다시 보고하지 않는다.
  - 정리: `today_*` 중 날짜 < 어제, `country_*`·`world` 중 `savedOn` < 어제 삭제. 해석할 수 없는 스냅샷도 삭제.
  - 같은 `prepare` 가 겹쳐 불리면 진행 중인 것에 합류한다(actor + 진행 중 Task 보관).
- 검증: 내일이 범위 밖일 때 오늘만 저장, 오늘 실패해도 정리 실행, 어제 이전 상세 삭제·어제 것 유지, 겹친 호출이 서버를 한 번만 부름(스텁 호출 횟수).

### 8. Remote config

- 파일: Domain `AppConfig.swift`, `UpdatePolicy.swift`, `UpdateRequirement.swift`, `AppVersion.swift`, `Notice.swift`, `ConfigError.swift`, `ConfigRepository.swift`; Data `RemoteConfigRepository.swift`, 매핑
- 변경:
  - `ConfigRepository`: `cachedConfig() async -> AppConfig?`, `refreshConfig(language:) async throws(ConfigError) -> AppConfig`, `visibleNotices(in: AppConfig, now: Date) -> [Notice]`, `dismissNotice(id: Int)`.
  - `AppVersion(string:)` — `1.2.3` 형식, 빠진 자리는 0. 해석 실패한 정책 버전은 `.invalidData`. `UpdatePolicy.requirement(for current: AppVersion)`: `< min` → `.required`, `< latest` → `.recommended`, 그 외 `.none`.
  - 쿼리는 `platform=ios`, `lang=<언어>`. 생성 클라이언트가 만드는 쿼리 순서가 `platform` → `lang` 인지 테스트로 고정(기록하는 `ClientTransport` 또는 `URLProtocol` 스텁) — 순서가 다르면 기획서의 캐시 주소 규칙과 어긋나므로 사용자에게 알린다(구현 중 확인).
  - 마지막 설정은 스냅샷 `config` 에 저장(JP 수치 없음, 정리 대상 아님). 앱 버전은 App 이 `CFBundleShortVersionString` 에서 읽어 넘긴다.
- 검증: `AppVersionTests`(비교, 자릿수 다름, 잘못된 형식), `UpdatePolicyTests`(세 분기), `RemoteConfigRepositoryTests`(정상, update null, 닫은 공지 거름, dismissible false 는 닫아도 보임, 기간 밖 공지 거름).

### 9. App 조립과 실행 시점

- 파일: `App/Sources/DI/AppContainer.swift`, `App/Sources/DI/SystemCurrentDateProvider.swift`, 앱 루트(활성화 처리하는 곳, 구현 중 확인), `App/Tests/AppContainer*Tests`
- 변경:
  - `AppContainer` 가 `UserDefaultsKeyValueStore()`, `FileSnapshotStore(directory:)`, 각 Repository, `DailyContentPreparer` 를 만든다. 51줄의 `/v1/config` 주석을 갱신한다. `featureFlags` 는 그대로.
  - 앱이 활성화될 때(`scenePhase == .active`) 뒤에서 `configRepository.refreshConfig(language:)` 와 `dailyContentPreparer.prepare(language:)` 를 부른다. 결과는 아직 화면에 쓰지 않는다.
  - 피처 뷰 생성(`AppContainer+Today.swift` 등)은 바꾸지 않는다(화면은 범위 밖).
- 검증: 빌드·전체 테스트. 시뮬레이터에서 실행해 로그(`Networking` category)에 `getConfig`, `getToday` 두 번, `getCountry` 가 찍히고, Application Support 아래 스냅샷 파일이 생기는지 확인.

### 9.5. 소수 초 날짜 해석 (구현 중 추가, 사용자 승인 2026-11-28)

- 발견: 9단계 시뮬레이터 확인에서 `getCountry` 가 `DecodingError.dataCorrupted` 로 실패했다. 서버의 `date-time`(`fetched_at`)은
  `2026-11-27T17:27:36.476271Z` 처럼 마이크로초를 붙이고, 소수 초가 0 이면 붙이지 않는다(Python `isoformat`). 생성 클라이언트의 기본
  `ISO8601DateTranscoder` 는 소수 초를 읽지 못한다. 나라 상세·세계 현황이 모두 해당한다.
- 파일: `Modules/Core/Networking/Sources/FlexibleISO8601DateTranscoder.swift`, `Modules/Core/Networking/Sources/APIClientFactory.swift`,
  `Modules/Core/Networking/Tests/FlexibleISO8601DateTranscoderTests.swift`, `Modules/Core/Networking/README.md`
- 변경: 소수 초가 있으면 그대로, 없으면 없는 형식으로 읽는 `DateTranscoder` 를 두고 `APIClientFactory` 가 `Configuration(dateTranscoder:)` 로 넘긴다. 서버는 바꾸지 않는다.
- 검증: 마이크로초·밀리초·소수 초 없음·잘못된 형식 테스트, 시뮬레이터에서 `country_<ISO2>_<lang>.json`·`world` 가 아니라 상세 저장본이 생기는지.

### 10. 문서

- 파일: `Modules/Core/Persistence/README.md`, `Modules/Core/Networking/README.md`(URLCache 메모리 전용), `docs/deferred-fixes.md`
- 변경: 이번에 정한 규칙을 적는다. `deferred-fixes.md` 의 "앱 언어"·"푸시" 항목에 `AppLanguageRepository` 가 생겼다고 덧붙인다(항목은 지우지 않음).
  기획서(`../Docs/기획서.md`, 이 저장소 밖)의 "오늘부터 며칠 치를 미리 받아 두고" 를 "내일 하루치"로 고쳐야 한다고 사용자에게 알린다(직접 고치지 않는다).

## 테스트 전략

Swift Testing, 이름 `동작_조건_기대결과`, 테스트 하나에 검증 하나. 네트워크·시계·`sleep` 에 기대지 않는다.

| 테스트 | 검증하는 분기 |
|---|---|
| `KeyValueStoreCodableTests`(템플릿) | 값 없음 → 기본값, 해석 실패 → `.decodingFailed`, 왕복 |
| `FileSnapshotStoreTests` | 없는 키 nil, 쓰기·읽기 왕복, 삭제, 접두사 목록, 백업 제외 속성 (2단계 판단에 따름) |
| `ServerErrorCodeTests` | 아는 코드, 모르는 코드 |
| `PersistenceFailureReportTests`(템플릿) | case 별 fingerprint |
| `LocalDateTests`, `AppLanguageResolveTests`, `LocalAppLanguageRepositoryTests` | 4단계 참고 |
| 매핑 테스트(기능별) | 정상, 비율 해석 실패, nullable, `unknown` 종교, 모르는 지도 키 |
| `RemoteTodayRepositoryTests` | 성공 시 저장, 400 `DATE_OUT_OF_RANGE` → `.dateOutOfRange`, 404 `ROTATION_NOT_STARTED`, 5xx → `.unavailable`, 네트워크 에러 보고, 취소는 보고 안 함, 저장 실패해도 결과 반환, `cached` 해석 실패 → nil + 보고 |
| `RemoteCountryRepositoryTests`, `RemoteWorldRepositoryTests` | 위와 같은 축 + 404 `COUNTRY_NOT_FOUND` → `.notFound`, 언어별 키 분리 |
| `DailyContentPreparerTests` | 7단계 참고 |
| `AppVersionTests`, `UpdatePolicyTests`, `RemoteConfigRepositoryTests`, 쿼리 순서 테스트 | 8단계 참고 |

기존 테스트 중 바뀌는 것: 없음(예상). `AppContainer*Tests` 는 생성자 변화에 맞춰 컴파일만 고칠 수 있다.

## 위험 요소

| 위험 | 가능성 | 대응 |
|---|---|---|
| 템플릿 2군 세션과 `Module.swift`·`Project+Templates.swift` 충돌 | 높음 | 0단계: 그 브랜치를 먼저 들이고 시작. 못 들였으면 사용자에게 순서를 묻는다 |
| 생성 클라이언트의 `/v1/config` 쿼리 순서가 `platform, lang` 이 아님 | 중간 | 8단계 테스트로 확인. 다르면 미들웨어로 정렬하지 말고 사용자에게 보고(서버 캐시 키 규칙 문제) |
| 비율 문자열이 서버에서 지수 표기 등 예상 밖 형식 | 낮음 | `.invalidData` 로 떨어지고 테스트가 고정. 운영 응답 한 번 확인 |
| 현지 날짜가 UTC 와 이틀 차이(UTC+14 등)로 **오늘**도 400 | 낮음 | `.dateOutOfRange` 를 화면이 구분할 수 있게 둔다. 화면 작업 때 처리 |
| 스냅샷 해석 실패(앱 업데이트로 DTO 변경) | 중간 | 해석 실패 스냅샷은 nil + 보고, 정리 때 삭제. DTO 를 바꿀 때는 키 이름에 버전을 붙인다(README 에 규칙) |
| `FileSnapshotStore` 테스트가 디스크를 써서 규약과 충돌 | 중간 | 2단계 판단 규칙대로 |
| URLCache 메모리 전용으로 재실행 직후 재검증 이득 없음 | 확정 | 의도한 비용. 응답이 작고 스냅샷이 먼저 보인다 |

## 롤백

단계별 커밋이므로 역순으로 되돌린다. 9단계를 되돌리면 앱 동작은 지금과 같다(Repository 를 쓰는 화면이 없다).
기기에 남은 스냅샷 폴더는 이후 버전이 쓰지 않으면 그대로 남으므로, 완전히 되돌릴 때는 같은 폴더를 지우는 정리 코드를 한 번 넣는다.
`Persistence` 모듈을 지울 때는 `Module.all`, `mayDepend`, `Data/Project.swift`, `App/Project.swift` 를 함께 되돌린다.
