# 리뷰 결정 기록: chore/app-store-submission

계획: `docs/plans/2026-12-02-privacy-policy-webview.md`(처리방침을 앱 안 WKWebView 화면으로 연다).

## 확정 결정

다음 리뷰는 이 결정을 기준으로 본다. 뒤집으려면 `번복 제안`으로 이유를 적는다.

| # | 결정 | 이유 |
|---|---|---|
| D1 | WebContent 프로세스가 종료되면 `webViewWebContentProcessDidTerminate` 에서 처음 주소(`parent.url`)를 한 번 다시 부른다. 다 불러오기 전에 또 종료되면 `.failed(.failed)` 로 넘긴다(R2-1). 회복 표시는 `didFinish` 와 "다시 시도"(reloadToken 변경)에서 풀린다(R3-1) | 종료 뒤 다른 콜백이 오지 않아 `.loaded` 상태로 빈 화면이 남는다(R1-1). 사용자 개입 없이 회복한다 |
| D2 | `targetFrame == nil`(새 창 요청)이면서 허용 호스트면 `.cancel` 후 같은 웹뷰에서 `load` 한다. `uiDelegate` 는 두지 않는다 | `uiDelegate` 가 없으면 새 창 요청이 무시돼 탭해도 반응이 없다(R1-4) |
| D3 | `WebLinkPolicy` 는 https 만 안에서 연다. 같은 호스트의 http 도 바깥으로 넘긴다 | http 는 ATS 가 막아 안에서 열면 오류 화면만 뜬다(R1-3) |
| D4 | 처리방침 주소는 확장자 없는 `https://olivebridge.net/allends/privacy?lang=` | Cloudflare Pages 가 `privacy.html` 을 같은 호스트의 `/allends/privacy` 로 308 리다이렉트한다(R1-5, curl 로 확인). 다른 호스트로 가는 리다이렉트는 없다 |
| D5 | DesignSystem·Today `Localizable.xcstrings` 의 Xcode 자동 수정은 이 작업에 넣지 않는다 | 계획 범위 밖이다(R1-2). 되돌렸다 |

## 라운드 이력

### 1라운드

- 리뷰 기준 스냅샷: `e847dca36324f5012f6740dd6998bd3408b41211`
- 처리(사용자 요청: 전부 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R1-1 | 반영 | `webViewWebContentProcessDidTerminate` 에서 다시 불러온다(D1) |
| R1-2 | 반영 | 두 `xcstrings` 의 자동 수정을 되돌렸다(D5) |
| R1-3 | 반영 | 허용 스킴을 `["https"]` 로 좁히고 http 테스트를 바깥 쪽으로 옮겼다(D3) |
| R1-4 | 반영 | 새 창 요청을 같은 웹뷰에서 연다(D2). 단위 테스트 없음(계획의 "Coordinator 는 테스트하지 않는다") |
| R1-5 | 반영 | 주소에서 `.html` 을 뺐다(D4). 테스트 주소도 맞췄다 |

### 2라운드

- 리뷰 기준 스냅샷: `dea228ffa1156873aa3da0c7df9cf1c765cb1b6f`
- 결과: Blocker·Should fix 없음. Consider 2건
- 처리(사용자 요청: 둘 다 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R2-1 | 반영 | 다시 불러오기는 한 번만. 다 불러오기 전에 또 종료되면 실패 화면, `didFinish` 에서 풀린다(D1 보강) |
| R2-2 | 반영 | 계획 문서의 주소와 https 문구를 D3·D4 에 맞췄다 |

### 3라운드

- 리뷰 기준 스냅샷: `709fdb7930445e4f3dd33a719267f1c16dd7881f`
- 결과: Blocker·Should fix 없음. Consider 1건
- 처리(사용자 요청: 반영)

| 항목 | 처리 | 한 줄 |
|---|---|---|
| R3-1 | 반영 | `updateUIView` 에서 reloadToken 이 바뀌면 `resetTerminationRecovery()` 로 회복 표시를 푼다(D1 보강) |

### 4라운드

- 리뷰 기준 스냅샷: `9ae0095d2a62040190ca052ba310a8856d3d21ea`
- 결과: Blocker·Should fix·Consider 없음
