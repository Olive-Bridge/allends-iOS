# 기능 작업 때 고칠 것

셋업 검토(2026-11-28)에서 찾았지만, 관련 기능을 만들 때 함께 고치기로 한 항목이다. 고치면 이 문서에서 지운다.

## 푸시 (긴급 지정)

- **알림 데이터 형식이 서버와 다르다.** `App/Sources/Push/PushPayload.swift` 는 템플릿대로 `link` 키를 읽는데,
  서버(`Server/app/services/push.py`)는 `{"type": "emergency", "iso2", "date"}` 를 보낸다. 지금은 알림을 탭해도 아무 화면도 열리지 않는다.
  기획서("앱의 데이터 받기")대로 그 나라를 바로 보여 주게 고친다.
- **FirebaseMessaging swizzling 이 켜져 있다.** 실행 로그에 "Remote Notifications proxy enabled" 가 찍힌다.
  메인 액터 async `UNUserNotificationCenterDelegate`(`AppDelegate`)와 겹칠 수 있으니 `FirebaseAppDelegateProxyEnabled = NO` 로 끄고
  APNs 토큰 전달과 알림 처리를 명시적으로 한다(재현은 안 했다).
- 토픽 `emergency_<lang>` 구독, 앱 언어를 바꿀 때 토픽 바꾸기, 개발 빌드 로그에 FCM 토큰 남기기(시험 메시지용).
  콘솔에서 토픽으로 시험 메시지를 보내면 실제 사용자에게 간다([App/Firebase/README.md](../App/Firebase/README.md)).
- 앱 언어는 이제 `AppLanguageRepository`(Domain, 구현 `LocalAppLanguageRepository`, `AppContainer.appLanguageRepository`)에서 읽는다(2026-11-28).
  토픽 `emergency_<lang>` 의 언어와 언어를 바꿨을 때의 토픽 교체는 이 값을 쓴다.

## 저장본 정리

- **정리와 새 저장이 겹치면 방금 받은 저장본을 지울 수 있다**(2026-11-28 리뷰 R2-5).
  `SnapshotCleaner` 는 `savedOn` 을 읽고 지우는 두 단계라 그 사이에 같은 키의 저장이 끼어들 수 있다.
  지금은 정리 중에 `world`·`country_…` 를 쓰는 곳이 없지만(피처가 `refreshStats`·`refreshDetail` 을 아직 부르지 않는다),
  피처를 연결하면 백그라운드에서 돌아오는 순간 세계 탭의 `refreshStats` 가 쓴 새 `world` 를 정리가 직전에 읽은 옛 날짜로 판단해 지울 수 있다.
  피처 연결 때 정리와 쓰기를 같은 격리(예: 저장소 쪽 "날짜가 이전일 때만 지우기")로 묶는다. 정리를 먼저 하는 순서(리뷰 결정 D6)는 그대로 둔다.

## 딥링크

- `WorldRoute(pathComponents:)` 가 나라 코드를 검증하지 않는다. 서버는 대문자 두 글자만 받으므로 대문자로 바꾸고 형식을 확인한다.
- 다른 탭에서 `allends://world/countries/KR` 을 열 때(탭 전환 + 스택 교체) 화면 동작을 시뮬레이터에서 한 번 확인한다.

## 모듈 의존

- **CI 가 중복 의존(redundant)을 아직 검사하지 않는다.** `ci.yml` 의 release-build 는 `tuist inspect dependencies --only implicit` 만 돌린다.
  2026-11-28 기준 `tuist inspect dependencies` 가 잡는 중복 의존은 아래뿐이다. 기능·통신 계층이 채워지면 대부분 저절로 사라진다.
  - 피처 4개(Today·World·MyPrayer·Settings) 구현이 자기 `*Interface`·Navigation 을 아직 import 하지 않고, `*Tests` 가 구현을 import 하지 않는다(자리표시자 화면).
  - (해결, 2026-11-28) 통신 계층 작업으로 앱이 Data·Domain 을, Data 가 Diagnostics 를 import 한다. 지금은 피처 항목만 남았다.
  남은 항목을 고치거나 지운 뒤 `--only implicit` 를 빼서 두 검사를 모두 켠다.

## 앱 언어

- 제목 서체 테마가 항상 `SerifScript.korean` 이다. 간체·번체 사용자는 `AppFontProvider(serifScript:)` 로 바꾼 테마를 쓰게 연결한다.
  앱 언어는 `AppLanguageRepository.currentLanguage()` 로 읽는다(2026-11-28). 화면 문구(`Localizable.xcstrings`)를 앱 언어로 바꾸는 일은 아직 없다.

## 디자인

- `accentSubtle`(#F7F8FC)이 흰 카드 위에서 거의 보이지 않는다(대비 기준 때문에 아주 옅다). 배지를 카드 위에 쓸 때 다시 본다.
- 다크 모드의 비활성 주 버튼(`accentFillDisabled`)이 활성 버튼과 비슷해 보인다.

## 뷰 구현(2026-11-29)에서 남긴 것

- **샘플 데이터 제거.** `Modules/Core/Domain/Sources/*+Sample.swift`·`SampleDate.swift` 와 App·데모가 넘기는 샘플
  (`AppContainer+*.swift` 의 `.sample`, 설정의 최신 버전 `SettingsSample`, 나의 기도 알림 시간 기본값 `ReminderTimes`)은
  Release 에도 들어간다. 서버·기기 기록을 연결하는 기능 단계에서 지운다.
- **핀·삭제 아이콘이 `AppIcon` 에 없다.** `pin`, `pin.fill`, `info.circle`, `minus.circle` 을 피처에서 SF Symbol 이름으로 직접 쓴다.
  DesignSystem 에 케이스를 더하고 바꾼다.
- **세계 탭 검색 필드 모양이 시안과 다르다.** `AppSearchField` 는 캡슐·`surfaceMuted` 바탕이고 시안은 흰 바탕·테두리·모서리 12 다.
- **수 표기에 자릿수 쉼표가 빠진다.** `.notation(.compactName)` 이 "5,153만" 대신 "5153만" 을 만든다.
- **라틴 문자 색인이 화면을 넘친다.** 세계 탭 색인은 영어 등에서 26칸 × 24pt 다. 목록 제목 행(약 500pt) 아래에서 시작하면
  탭 바 아래로 넘친다. 번역 단계에서 칸 높이를 줄이거나 일부 글자를 점으로 접는다.
- **강조 바탕 위 작은 글자의 시안 색.** 세계 현황 카드와 연속 기록 카드의 작은 글자는 시안의 `onAccentSecondary`(#E0E6F5, 3.9:1)가
  4.5:1 에 못 미쳐 `onAccent`(흰색)로 바꿨다. 위계를 색으로 다시 나누려면 시안에서 대비를 맞춘 색을 받는다.
- **기도 완료를 VoiceOver 로 알리기.** 기도 버튼이 완료 표시로 바뀌면 포커스가 다른 곳으로 옮겨진다.
  기도를 저장하는 기능 단계에서 `AccessibilityNotification.Announcement` 로 완료를 알린다.
- **Joshua Project 표기가 두 군데서 온다.** 국가 상세는 서버 `attribution`(문구 전체가 링크), 세계 탭·설정은 앱의
  `JoshuaProjectAttribution`(지역화된 문구, "Joshua Project" 만 링크)이다. 기능 단계에서 한쪽으로 정한다.
- **영어로 대신 온 본문의 VoiceOver 언어.** 요청한 언어의 글이 없으면 `content.language` 가 영어로 온다. 지금은 앱 언어 음성으로 읽는다.
  본문·기도제목 `AttributedString` 에 언어 속성을 넣는다.

