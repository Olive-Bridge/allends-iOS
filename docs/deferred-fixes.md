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

## 딥링크

- `WorldRoute(pathComponents:)` 가 나라 코드를 검증하지 않는다. 서버는 대문자 두 글자만 받으므로 대문자로 바꾸고 형식을 확인한다.
- 다른 탭에서 `allends://world/countries/KR` 을 열 때(탭 전환 + 스택 교체) 화면 동작을 시뮬레이터에서 한 번 확인한다.

## 모듈 의존

- **CI 가 중복 의존(redundant)을 아직 검사하지 않는다.** `ci.yml` 의 release-build 는 `tuist inspect dependencies --only implicit` 만 돌린다.
  2026-11-28 기준 `tuist inspect dependencies` 가 잡는 중복 의존은 아래뿐이다. 기능·통신 계층이 채워지면 대부분 저절로 사라진다.
  - 피처 4개(Today·World·MyPrayer·Settings) 구현이 자기 `*Interface`·Navigation 을 아직 import 하지 않고, `*Tests` 가 구현을 import 하지 않는다(자리표시자 화면).
  - 앱이 Data·Domain 을, Data 가 Diagnostics 를 아직 import 하지 않는다(통신 계층 작업에서 연결).
  남은 항목을 고치거나 지운 뒤 `--only implicit` 를 빼서 두 검사를 모두 켠다.

## 앱 언어

- 제목 서체 테마가 항상 `SerifScript.korean` 이다. 간체·번체 사용자는 `AppFontProvider(serifScript:)` 로 바꾼 테마를 쓰게 연결한다.

## 디자인

- `accentSubtle`(#F7F8FC)이 흰 카드 위에서 거의 보이지 않는다(대비 기준 때문에 아주 옅다). 배지를 카드 위에 쓸 때 다시 본다.
- 다크 모드의 비활성 주 버튼(`accentFillDisabled`)이 활성 버튼과 비슷해 보인다.
