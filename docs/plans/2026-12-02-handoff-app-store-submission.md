# 인계: 앱스토어 첫 제출 준비

> 다른 컴퓨터의 Claude 에게. 이 문서만 보고 이어서 작업한다. 대화 이력은 없다.
> 결정은 이미 끝났다(1절). 다시 논의하지 말고 2절의 코드 작업부터 한다.
> 브랜치는 `main` 에서 새로 판다(예: `chore/app-store-submission`). `main` 직접 커밋은 훅이 막는다.

## 0. 이 문서와 함께 옮겨야 하는 파일

아래 파일은 이 문서를 쓴 컴퓨터에서 만들었고 아직 커밋 전이다. 없으면 먼저 받아 온다.

| 파일 | 내용 |
|---|---|
| `docs/app-store-metadata.md` | 7개 언어 앱스토어 설명·키워드. 성경 구절은 원문과 대조를 마쳤다 |
| `docs/site/allends/support.html` | 지원 페이지(7개 언어 한 파일, `?lang=` 로 언어 고름) |
| `docs/site/allends/privacy.html` | 개인정보 처리방침(7개 언어). **Analytics 를 뺀 상태 기준** |
| `docs/site/allends/site.css`, `lang.js` | 두 페이지 공용 스타일·언어 전환 |

---

## 1. 결정 사항 (재논의 금지)

### 앱 동작
- **Firebase Analytics 를 뺀다.** 대략적 위치(IP 기반)·제품 상호 작용 수집을 없애 개인정보 레이블을 줄이기 위해서다. Crashlytics 와 Messaging 은 남긴다.
- 설정 › 정보에 **개인정보 처리방침 링크**를 둔다(심사 가이드라인 5.1.1(i) 필수).
- 오류 신고 화면 문구 "개인정보는 보내지 않아요"는 **그대로 둔다**(기기 모델·언어만으로는 개인정보가 아니다).

### App Store Connect 답변 (기록용, 사람이 입력)
| 항목 | 답 |
|---|---|
| 콘텐츠 권한(타사 콘텐츠) | 예 / 권리 있음 (Joshua Project, Unsplash, Natural Earth, UN M49) |
| 연령 등급 | 모든 항목 없음/아니요 → 4+ |
| 손쉬운 사용 레이블 | 더 큰 텍스트, 어두운 인터페이스, 동작 줄이기. VoiceOver·음성 제어는 실기기 확인 후. 충분한 대비는 보류 |
| 중국 보안 평가 · AI 생성 콘텐츠 | 아니요. 단, **중국 본토는 배포 국가에서 뺀다** |
| 사용 가능 국가 | 모든 나라 − 중국 본토 |
| EU DSA | 비즈니스 › 계약 › 규정 준수에서 **거래자 계정 아님** |
| 기본 언어 | English (U.S.) |
| 현지화 | 13개: 영어(미국·영국·캐나다·호주), 한국어, 스페인어(멕시코·스페인), 포르투갈어(브라질·포르투갈), 프랑스어·프랑스어(캐나다), 중국어 간체·번체 |
| 암호화 | `ITSAppUsesNonExemptEncryption = false` 이미 설정됨 |

### 앱 개인정보 레이블 (Analytics 제거 후)
"데이터 수집함" → 예. 모두 **사용자에게 연결 안 됨 · 추적 안 함 · 목적: 앱 기능**.

| 유형 | 출처 |
|---|---|
| 진단 › 충돌 데이터 | Crashlytics |
| 진단 › 기타 진단 데이터 | Crashlytics 비치명 오류·기기/OS 정보 |
| 식별자 › 기기 ID | Crashlytics 설치 ID, FCM 등록 토큰 |
| 사용자 콘텐츠 › 고객 지원 | 오류 신고 |

### 이름·부제 (모든 언어 "AllEnds - …" 형식)
| 현지화 | 이름 | 부제 |
|---|---|---|
| 영어 4종 | AllEnds - Mission Prayer | Daily Prayer for the Nations |
| 한국어 | AllEnds - 땅끝기도 | 열방을 위한 매일의 기도 |
| 스페인어 2종 | AllEnds - Oración Misionera | Ora cada día por las naciones |
| 포르투갈어 2종 | AllEnds - Oração Missionária | Oração diária pelas nações |
| 프랑스어 2종 | AllEnds - Prière missionnaire | Prier pour une nation par jour |
| 중국어 간체 | AllEnds - 宣教代祷 | 每日为列国祷告 |
| 중국어 번체 | AllEnds - 宣教代禱 | 每日為列國禱告 |

### 앱 안의 앱 이름 (앱스토어 이름과 맞춤)
- **홈 화면 이름**: 7개 언어 모두 `AllEnds`. 한국어도 `땅끝기도` 를 쓰지 않는다(홈 화면은 약 12자를 넘으면 잘려서 앞부분만 쓴다).
- **설정 탭 맨 위 작은 글씨**(`AppScreenHeader` 의 eyebrow): 언어별 앱스토어 이름 전체. 위 표의 "이름" 열과 글자 하나까지 같게 한다.

---

## 2. 코드 작업

### T1. Firebase Analytics 제거
- `App/Project.swift`
  - 의존 `.external(name: "FirebaseAnalyticsCore")` 와 위 주석을 지운다.
  - 빌드 설정 `GOOGLE_ANALYTICS_REGISTRATION_WITH_AD_NETWORK_ENABLED` 와 주석을 지운다.
- `App/Sources/Tracking/FirebaseEventTracker.swift` 삭제, `App/Tests/FirebaseEventTrackerTests.swift` 삭제.
- `App/Sources/DI/AppContainer.swift`
  - `makeEventTracker` 는 결정과 관계없이 `LoggerEventTracker(logger:)` 를 돌려준다. 인자가 필요 없어지면 시그니처를 줄이고 호출부(약 157행)도 고친다.
  - 24행 근처 문서 주석의 `FirebaseEventTracker` 언급을 지운다.
  - `App/Tests/AppContainerEventTrackerTests.swift` 를 새 동작에 맞춘다(모든 결정에서 로그 트래커).
- `App/Sources/Diagnostics/FirebaseBootstrap.swift`
  - `import FirebaseAnalytics`, `Analytics.setAnalyticsCollectionEnabled(false)` 를 지운다.
  - 문서 주석의 "Analytics" 언급을 고친다(Release: Crashlytics·Messaging, Debug: Messaging 만).
- `Modules/Core/Tracking/README.md` 에서 Firebase Analytics 를 전송 수단으로 설명한 부분을 고친다(지금은 로그 트래커만).
- `tuist install` → `tuist generate` 로 다시 만든다.
- 확인: 빌드 산출물에 `GoogleAppMeasurement` 가 링크되지 않아야 한다. Crashlytics·Messaging 은 Analytics 에 의존하지 않는다. 남아 있으면 원인을 찾아 보고한다.
- 영향: Crashlytics breadcrumb(크래시 직전 화면 기록)가 사라진다. 결정된 사항이다.

### T2. `App/Resources/PrivacyInfo.xcprivacy` 를 레이블과 맞춤
`NSPrivacyCollectedDataTypes` 를 아래 네 개로 맞춘다. 모두 `Linked=false`, `Tracking=false`, 목적 `NSPrivacyCollectedDataTypePurposeAppFunctionality`.
- `NSPrivacyCollectedDataTypeCrashData` (있음)
- `NSPrivacyCollectedDataTypeOtherDiagnosticData` (추가)
- `NSPrivacyCollectedDataTypeDeviceID` (추가)
- `NSPrivacyCollectedDataTypeCustomerSupport` (추가)
- `NSPrivacyCollectedDataTypeProductInteraction` 은 **삭제**

`NSPrivacyTracking=false`, UserDefaults `CA92.1` 은 그대로 둔다.

### T3. 설정 › 정보에 개인정보 처리방침 링크
- `Modules/Features/Settings/Sources/SettingsView.swift` 의 `InfoSection` 에 행을 더한다. 누르면 `Link` 로 Safari 에서 연다(기존 데이터 출처 링크와 같은 방식·같은 `accent` 색).
- URL 은 상수 한 곳에 둔다. 주소는 **호스팅이 정해지면 채운다**(후보 `https://olivebridge.net/allends/privacy.html`). 정해지지 않았으면 사용자에게 묻는다.
- 앱 언어를 `?lang=` 로 붙여 연다. 페이지가 받는 값: `ko en es pt fr zh-Hans zh-Hant`(= `AppConstants.supportedLanguages`).
- 문구(Settings 모듈 `Localizable.xcstrings`):

  | ko | en | es | pt | fr | zh-Hans | zh-Hant |
  |---|---|---|---|---|---|---|
  | 개인정보 처리방침 | Privacy Policy | Política de privacidad | Política de Privacidade | Politique de confidentialité | 隐私政策 | 隱私權政策 |

- 문구를 더했으므로 `Scripts/font-subset.sh` 를 다시 돌리고 결과를 함께 커밋한다.
- 테스트: URL 조립(`?lang=`)을 단위 테스트로 확인한다. 기존 Settings 테스트 패턴을 따른다.

### T4. 앱 이름을 앱스토어 이름과 맞춤
- **홈 화면 이름**: `App/Resources/InfoPlist.xcstrings` 의 `CFBundleDisplayName` 에서 `ko` 현지화(`땅끝기도`)를 지운다. 그러면 모든 언어가 Info.plist 기본값 `APP_DISPLAY_NAME`(`AllEnds`)을 쓴다. 키에 달린 주석("한국어만 땅끝기도로 바꾸고…")도 고친다. 현지화가 하나도 남지 않으면 키나 파일을 정리해도 된다(빌드가 InfoPlist.xcstrings 를 참조하는지 먼저 확인).
- **설정 탭 eyebrow**: `Modules/Features/Settings/Sources/SettingsView.swift` 44행의 `String(localized: "땅끝기도", …)` 를 앱스토어 이름으로 바꾼다. 한국어가 원문이므로 키를 `"AllEnds - 땅끝기도"` 로 바꾸고, 43행 주석도 고친다. Settings 모듈 `Localizable.xcstrings` 에서 옛 키 `땅끝기도` 를 지우고 새 키에 번역을 넣는다.

  | ko | en | es | pt | fr | zh-Hans | zh-Hant |
  |---|---|---|---|---|---|---|
  | AllEnds - 땅끝기도 | AllEnds - Mission Prayer | AllEnds - Oración Misionera | AllEnds - Oração Missionária | AllEnds - Prière missionnaire | AllEnds - 宣教代祷 | AllEnds - 宣教代禱 |

- 문구가 바뀌었으므로 `Scripts/font-subset.sh` 를 다시 돌린다(T3 와 한 번에 돌려도 된다).
- 스냅샷 테스트가 설정 화면을 찍고 있으면 기준 이미지를 다시 만든다.

### T5. 커밋·검증
- `./.claude/scripts/xcbuild.sh build`, `./.claude/scripts/xcbuild.sh test` 통과.
- 커밋은 나눈다.
  1. `chore: Firebase Analytics 를 뺀다`
  2. `chore: 개인정보 매니페스트를 수집 항목과 맞춘다`
  3. `feat: 설정에 개인정보 처리방침 링크를 둔다`
  4. `feat: 앱 이름을 앱스토어 이름과 맞춘다` (홈 화면 AllEnds, 설정 eyebrow)
  5. `docs: 앱스토어 메타데이터와 지원·개인정보 페이지를 더한다` (0절 파일 + 이 문서)
- PR 을 열고 리뷰(`/ios-review`)를 받는다.

---

## 3. 웹 페이지 (코드 밖, 사람이 확인)

`docs/site/allends/` 의 자리표시자를 채운 뒤 호스팅한다.

| 자리표시자 | 개수 | 내용 |
|---|---|---|
| `support@example.com` | 28 | 실제 문의 이메일 |
| `{{EFFECTIVE_DATE}}` | 7 | 시행일 |
| `{{PRIVACY_OFFICER}}` | 7 | 개인정보 보호책임자 이름·직책 |
| `{{REPORT_RETENTION}}` | 7 | 오류 신고 보관 기간 |
| `{{SERVER_LOG_RETENTION}}` | 7 | 서버 접속 기록 보관 기간 |

- 서버 두 항목은 `../Server` 설정을 보고 채운다. 서버가 국외 클라우드에 있으면 한국어판 "처리 위탁과 국외 이전" 표에 호스팅 업체를 더한다.
- "진단 정보 90일"은 Firebase Crashlytics 보관 기간이다. 공개 전에 Firebase 문서로 한 번 더 확인한다.
- **T1 이 배포되기 전에는 처리방침을 공개하지 않는다**(내용이 Analytics 제거 기준).

App Store Connect 에는 현지화마다 언어를 붙여 넣는다.
- 지원 URL: `…/support.html?lang=<ko|en|es|pt|fr|zh-Hans|zh-Hant>`
- 개인정보 처리방침 URL: `…/privacy.html?lang=…`
- 마케팅 URL: 비워 둔다(선택 항목).

---

## 4. App Store Connect 입력 순서 (사람)

1. 앱 정보: 기본 언어 English (U.S.), 13개 현지화의 이름·부제(1절 표)
2. 각 현지화: 설명·키워드(`docs/app-store-metadata.md`), 지원 URL
3. 앱 개인정보: 처리방침 URL, 데이터 유형(1절 표)
4. 연령 등급, 콘텐츠 권한, 손쉬운 사용 레이블(1절 표)
5. 가격 및 사용 가능 여부: 무료, 중국 본토 제외
6. 비즈니스: DSA 거래자 아님
7. App Review 메모: "국가 데이터 Joshua Project(약관에 따라 출처 표기), 사진 Unsplash License, 지도 Natural Earth(퍼블릭 도메인). 계정 없이 모든 기능 사용 가능."
