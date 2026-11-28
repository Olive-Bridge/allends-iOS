# Persistence

기기 안 저장소를 맡는다. 키-값 설정(UserDefaults)과 서버 응답 스냅샷(파일)을 이 모듈에 가둔다.
Foundation 외에는 import 하지 않는다(Testing 타깃은 락 때문에 `os` 도 쓴다).
Domain 을 모르므로 엔티티와의 변환은 Data 가 맡는다.

의존 방향: Data → Persistence. App 이 조립한다. Feature 는 이 모듈을 모르고 Domain 의 Repository 만 쓴다.
비밀값(토큰 등)은 여기 두지 않는다.

## 구성

| 위치 | 내용 |
|---|---|
| `Sources/PersistenceError.swift` | `encodingFailed`, `decodingFailed`, `storeUnavailable`, `operationFailed`. 원인 에러는 담지 않는다 |
| `Sources/KeyValueStore.swift` | 원시 `Data` 저장 프로토콜(동기) |
| `Sources/SettingKey.swift` | 값 타입과 기본값을 가진 키 |
| `Sources/KeyValueStore+Codable.swift` | `value(for:)`, `setValue(_:for:)`. JSON 인코딩과 기본값 처리 |
| `Sources/UserDefaultsKeyValueStore.swift` | UserDefaults 어댑터. 모든 키 앞에 `persistence.` 를 붙인다 |
| `Sources/SnapshotStore.swift` | 응답 스냅샷 저장 프로토콜(비동기) |
| `Sources/FileSnapshotStore.swift` | 파일 구현(`actor`). 키마다 `<키>.json` |
| `Testing/Sources/` | `InMemoryKeyValueStore`, `InMemorySnapshotStore`(`values` 로 저장 결과 확인), `FailingSnapshotStore` |

## 동작 규칙

### 키-값 설정

- 어댑터(`UserDefaultsKeyValueStore`)는 원시 `Data` 만 넘긴다. 인코딩·기본값 로직은 protocol extension 에 있어
  `InMemoryKeyValueStore` 로 테스트한다. 어댑터는 디스크에 쓰므로 단위 테스트하지 않는다.
- 값이 없으면 `SettingKey.defaultValue`, 해석하지 못하면 `.decodingFailed` 를 던진다.
- `UserDefaults` 는 SDK 에서 `Sendable` 이 아니라 인스턴스 대신 `suiteName` 만 보관한다.
- 키 이름은 쓰는 쪽(Data 의 Repository)이 `private enum` 에 모은다.
- UserDefaults 는 Required Reason API 다. 앱의 `PrivacyInfo.xcprivacy` 에 `CA92.1`(앱 전용)을 선언해 두었다.
  앱 그룹으로 공유하게 되면 `1C8F.1` 을 더한다.

### 응답 스냅샷

- `SnapshotStore` 는 서버 응답 하나를 통째로 저장·삭제한다(키 하나 = 스냅샷 하나). 질의가 없어 SwiftData 를 쓰지 않는다.
- `FileSnapshotStore`(actor)는 키마다 `<키>.json` 파일 하나를 `.atomic` 으로 쓴다. 키는 `[A-Za-z0-9_-]` 만 쓴다.
  그 밖의 문자는 `preconditionFailure` 다(키는 Data 가 만든다).
- 폴더는 App 이 정한다(`Application Support/<하위 폴더>`). 시스템이 비울 수 있는 `Caches` 에는 두지 않는다.
  첫 사용 때 폴더를 만들고 `isExcludedFromBackup` 을 켠다.
- 실패: 폴더 생성·백업 제외 실패 `.storeUnavailable`, 읽기·쓰기·삭제·목록 실패 `.operationFailed`.
  없는 키 읽기는 `nil`, 없는 키 삭제는 성공이다.
- 저장 날짜는 파일 수정 시각(Required Reason API `C617.1`)이 아니라 스냅샷 안에 담는다. 형식은 Data 가 정한다.
- 저장 형식(DTO)을 바꿀 때는 키 이름에 버전을 붙인다(예: `country_v2_…`). 옛 키는 해석 실패로 보고되고 정리 때 지워진다.
- `FileSnapshotStore` 는 디스크에 그대로 넘기는 얇은 어댑터라 단위 테스트하지 않는다(테스트 규약: 디스크에 의존하지 않는다).
  Data 테스트는 `InMemorySnapshotStore`, `FailingSnapshotStore` 를 쓴다.

## 쓰는 곳 (Data)

| 저장소 | 키 | 내용 | 정리 |
|---|---|---|---|
| `KeyValueStore` | `selectedLanguage` | 사용자가 고른 앱 언어(`LocalAppLanguageRepository`) | 없음 |
| `KeyValueStore` | `dismissedNoticeIDs` | 닫은 공지 id(`RemoteConfigRepository`) | 없음 |
| `SnapshotStore` | `today_<yyyy-MM-dd>` | 그 날의 나라 코드 | 날짜가 어제보다 이전이면 지운다 |
| `SnapshotStore` | `country_<ISO2>_<lang>` | 나라 상세(언어의 `-` 는 `_`). Joshua Project 수치 포함 | 저장일이 어제보다 이전이면 지운다 |
| `SnapshotStore` | `world` | 세계 현황. Joshua Project 수치 | 저장일이 어제보다 이전이면 지운다 |
| `SnapshotStore` | `country-list`, `config` | 나라 목록, 마지막 원격 설정 | 없음(새로 받으면 바뀐다) |

스냅샷은 Data 의 `Snapshot` 봉투(`savedOn` + 저장용 DTO)로 저장한다. 정리는 `SnapshotCleaner` 가, 실행은 `DailyContentPreparer` 가 한다.
