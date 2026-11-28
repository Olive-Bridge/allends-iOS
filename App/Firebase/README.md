# Firebase 설정 파일

빌드 설정마다 `GoogleService-Info.plist` 를 하나씩 둔다. 두 파일 모두 저장소에 올리지 않는다(`.gitignore`).
두 앱은 같은 Firebase 프로젝트(`allends-960e3`)에 있다. 서버가 이 프로젝트로 긴급 지정 푸시를 보내므로,
개발 앱도 실제 푸시를 받아 끝까지 시험할 수 있다.

| 폴더 | 앱 | APNs 키 (Firebase 클라우드 메시징 설정) |
|---|---|---|
| `Debug/` | `com.olivebridge.allends.dev` (AllEnds Dev) | sandbox 키 → 개발용 칸 |
| `Release/` | `com.olivebridge.allends` | production 키 → 프로덕션 칸 |

- 빌드할 때 `Scripts/firebase-config.sh` 가 그 설정의 파일을 앱에 넣는다. 파일 속 `BUNDLE_ID` 가 앱과 다르면 빌드가 멈춘다.
- 파일이 없으면 Firebase 없이 빌드된다(CI 가 이 경우다).
- Debug 는 Firebase 를 켜되 Crashlytics·Analytics 수집은 끈다. 개발 앱에서 FCM 푸시를 받기 위해서다(`FirebaseBootstrap`).
- 단위 테스트를 돌릴 때는 Debug 라도 Firebase 를 켜지 않는다.
- 다른 맥에서 빌드하려면 Firebase 콘솔에서 각 앱의 파일을 받아 같은 자리에 둔다.

## 주의: 시험 푸시

개발 앱도 실제 토픽(`emergency_<lang>`)을 구독한다. Firebase 콘솔에서 **토픽으로** 시험 메시지를 보내면 실제 사용자 전원에게 간다.
시험은 콘솔의 "테스트 메시지 보내기"에 **기기의 FCM 토큰**을 넣어서 보낸다.
