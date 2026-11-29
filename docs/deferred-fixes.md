# 기능 작업 때 고칠 것

셋업 검토(2026-11-28)에서 찾았지만, 관련 기능을 만들 때 함께 고치기로 한 항목이다. 고치면 이 문서에서 지운다.

## 딥링크

- 다른 탭에서 `allends://world/countries/KR` 을 열 때(탭 전환 + 스택 교체) 화면 동작을 시뮬레이터에서 한 번 확인한다.

## 모듈 의존

- **CI 가 중복 의존(redundant)을 아직 검사하지 않는다.** `ci.yml` 의 release-build 는 `tuist inspect dependencies --only implicit` 만 돌린다.
  2026-11-28 기준 `tuist inspect dependencies` 가 잡는 중복 의존은 아래뿐이다. 기능·통신 계층이 채워지면 대부분 저절로 사라진다.
  - 피처 4개(Today·World·MyPrayer·Settings) 구현이 자기 `*Interface`·Navigation 을 아직 import 하지 않고, `*Tests` 가 구현을 import 하지 않는다(자리표시자 화면).
  - (해결, 2026-11-28) 통신 계층 작업으로 앱이 Data·Domain 을, Data 가 Diagnostics 를 import 한다. 지금은 피처 항목만 남았다.
  남은 항목을 고치거나 지운 뒤 `--only implicit` 를 빼서 두 검사를 모두 켠다.

## 디자인

- `accentSubtle`(#F7F8FC)이 흰 카드 위에서 거의 보이지 않는다(대비 기준 때문에 아주 옅다). 배지를 카드 위에 쓸 때 다시 본다.
- 다크 모드의 비활성 주 버튼(`accentFillDisabled`)이 활성 버튼과 비슷해 보인다.

## 뷰 구현(2026-11-29)에서 남긴 것

- **핀·삭제 아이콘이 `AppIcon` 에 없다.** `pin`, `pin.fill`, `info.circle`, `minus.circle` 을 피처에서 SF Symbol 이름으로 직접 쓴다.
  DesignSystem 에 케이스를 더하고 바꾼다.
- **세계 탭 검색 필드 모양이 시안과 다르다.** `AppSearchField` 는 캡슐·`surfaceMuted` 바탕이고 시안은 흰 바탕·테두리·모서리 12 다.
- **수 표기에 자릿수 쉼표가 빠진다.** `.notation(.compactName)` 이 "5,153만" 대신 "5153만" 을 만든다.
- **중국어(간체·번체)의 세계 탭 색인이 국가명과 맞지 않는다**(2026-11-29 리뷰 R1-12). 앱 언어로 중국어를 고를 수 있게 되면서,
  색인 바는 A~Z 인데 국가명은 한자라 이름마다 첫 한자로 섹션이 하나씩 맨 뒤에 생기고 색인 바는 어느 섹션과도 맞지 않는다.
  번역 단계에서 병음 첫 글자로 묶거나(`CFStringTransform` 등) 중국어에서는 색인 바를 숨긴다.
- **라틴 문자 색인이 화면을 넘친다.** 세계 탭 색인은 영어 등에서 26칸 × 24pt 다. 목록 제목 행(약 500pt) 아래에서 시작하면
  탭 바 아래로 넘친다. 번역 단계에서 칸 높이를 줄이거나 일부 글자를 점으로 접는다.
- **강조 바탕 위 작은 글자의 시안 색.** 세계 현황 카드와 연속 기록 카드의 작은 글자는 시안의 `onAccentSecondary`(#E0E6F5, 3.9:1)가
  4.5:1 에 못 미쳐 `onAccent`(흰색)로 바꿨다. 위계를 색으로 다시 나누려면 시안에서 대비를 맞춘 색을 받는다.
- **Joshua Project 표기가 두 군데서 온다.** 국가 상세는 서버 `attribution`(문구 전체가 링크), 세계 탭·설정은 앱의
  `JoshuaProjectAttribution`(지역화된 문구, "Joshua Project" 만 링크)이다. 기능 단계에서 한쪽으로 정한다.
- **영어로 대신 온 본문의 VoiceOver 언어.** 요청한 언어의 글이 없으면 `content.language` 가 영어로 온다. 지금은 앱 언어 음성으로 읽는다.
  본문·기도제목 `AttributedString` 에 언어 속성을 넣는다.

