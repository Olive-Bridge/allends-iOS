# 리뷰 결정 기록: claude/ios-view-implementation-31811f

계획: `docs/plans/2026-11-29-view-implementation.md`

## 확정 결정

다음 리뷰는 이 결정을 기준으로 본다. 뒤집으려면 이유를 들어 `번복 제안`으로 올린다.

| 결정 | 이유 |
| --- | --- |
| 다크 종교 색 4개(이슬람 `#6A9A8D`, 힌두교 `#CB8667`, 민족 종교 `#9A7F6C`, 미상 `#5E5A54`)는 지금 값으로 확정한다. 시안 확인 항목으로 남기지 않는다 | 사용자 결정(2026-11-29). 시안에 있는 4색의 명도 변화에 맞춰 정했다 |
| `PrayerSummary.recentDays` 는 `[PrayerDayStatus]`(기도함 / 기도 안 함 / 기록 전)이고, 요일 표시용 `today` 를 둔다 | 계획의 `[Bool]` 로는 "빠진 날"과 "설치 전 날"을 구분할 수 없다. 처음 설치한 날 지난 6일이 엑스로 보이는 것을 막는다(사용자 결정) |
| 연속 기록 0일이면 "오늘부터 함께해요 / 오늘 첫 기도를 시작해 보세요"를 보이고, 날짜 원은 체크·엑스·빈 원으로 상태를 나타낸다 | 사용자 결정. 시안과 계획에 없는 상태를 채운다 |
| `WorldSummary` 에 전체·대륙별 나라 수를 둔다 | 계획 8단계가 대륙 탭 개수를 샘플에 두라고 했다. 목록 34개국으로는 계산할 수 없다 |
| 새 색 토큰 `accentTint`(고정 행·안내 박스), `controlTrack`(세그먼트·진행 막대 홈)을 둔다. `accentSubtle` 은 바꾸지 않는다 | `accentSubtle` 을 시안 값으로 바꾸면 기존 `accent / accentSubtle` 대비(4.5:1)가 깨진다 |
| `accentTint` 는 시안 `#F1F4FB` 대신 `#F3F5FC` 다 | 위에 올리는 `textSecondary` 가 4.47:1 이라 4.5:1 을 넘도록 한 단계 밝혔다(R1-4) |
| 강조 바탕 위 작은 글자는 `onAccent` 를 쓴다. `onAccentSecondary` 는 큰 글자에만 쓴다 | 토큰 규약(3.9:1). 시안 색 복원은 deferred-fixes 에 남겼다(R1-4) |
| 수치 글자는 `TypographyTokens` 의 `figureXLarge/Large/Medium/Small`, 가장 작은 글자는 `footnote` 를 쓴다. `.font(.title.bold())` 같은 직접 지정은 국기 이모지·아이콘 크기에만 남긴다 | 기존 `.appText(\.x)` 패턴과 Dynamic Type 확대를 한 곳에서 관리한다(R1-16) |
| 세계 목록은 plain `List` 에 행마다 둥근 카드 배경(`CardRowBackground`)을 그린다 | insetGrouped 는 섹션마다 여백을 다르게 줄 수 없다. 밀기·끌기를 지키려고 `List` 는 유지한다 |
| 기도 버튼은 한 번 누르면 "기도했어요"로 바뀌고 다시 누를 수 없다 | 기획서 53행 "하루에 한 번, 자정까지"(R1-1) |
| 고정 순서 편집은 보이는 고정 나라가 2개 이상일 때만 켜져 있다 | 대륙 탭·검색으로 '완료' 버튼이 사라지면 편집 모드에서 빠져나갈 수 없다(R1-2) |
| 세계 탭 목록 제목의 수는 검색 중이면 "검색 결과 N개국", 아니면 대륙의 전체 나라 수다 | 사용자 결정(R1-20) |
| 기도한 나라가 없으면 정렬 세그먼트를 숨기고 빈 상태 문구를 보인다 | 사용자 결정(R1-19) |
| "<나라>을/를 위해 기도했어요"의 조사는 받침으로 고른다. 한글이 아니면 고려하지 않는다 | 사용자 결정. 다국어는 번역 단계에서 문구 구조를 다시 본다 |
| ~~앱 언어 판정은 `AppLanguage.matching`(`Bundle.preferredLocalizations`)으로 한다~~ **대체됨:** `main` 병합 뒤 Domain 의 `AppLanguage.resolve(preferredLanguages:)` 를 쓴다(아래 병합 결정 참조) | 처음 이유: 화면 문구는 OS 가 고르므로 판정 기준이 같아야 설정 화면 표시가 맞는다(R2-1·R3-1). 같은 판정이 두 곳에 있으면 어긋나서 Domain 쪽 하나로 합쳤다 |
| 세계 목록 상태 판정(순서 편집 가능, 검색 중)은 `WorldListState` 순수 함수로 둔다. 공백뿐인 검색어는 검색이 아니다 | 경계값 테스트(R2-2) |
| 보이는 고정 나라가 1개 이하가 되면 편집 상태(`isEditingPinned`)도 끈다 | 탭을 다시 바꿨을 때 누르지 않은 편집 모드가 돌아오지 않게 한다(R2-3) |
| 기도한 뒤 표시는 버튼이 아니라 정적 글자(`PrayedBadge`)다 | 누를 수 없는 완료 표시를 VoiceOver 가 "흐리게 표시됨" 버튼으로 읽지 않게 한다(R2-5). R1-1 결정의 구현을 바꾼 것이다 |
| `main` 의 서버 통신 계층(#5)과 병합하면서 화면은 `main` 의 Domain 모델(`CountryDetail`·`CountrySummary`·`CountryStats`·`CountryContent`·`PartOfTotal`·`WorldStats`, 비율은 `Decimal`, 종교는 `.nonreligious`)을 그대로 쓴다. 이 브랜치의 `UnreachedStat`·`WorldSummary`·`CountrySituation` 은 지웠다 | 서버 응답 매핑과 Data 테스트가 그 모델에 묶여 있다. 화면이 따로 모델을 두면 기능 단계에서 다시 옮겨야 한다 |
| `stats` 가 없으면 정보 카드를, `content` 가 없으면 나라 상황·기도제목을 빼고 나머지를 보인다 | 서버 규칙: 수치 원천 장애 때 `stats` 만 `null`, 게시된 글이 없으면 `content` 가 `null` |
| 본문·기도제목은 서버 서식 `<b>`·`<br>`·`<span class="accent">` 를 `CountryBodyText` 로 해석해 한 덩어리 글자로 보인다. 다른 태그는 지운다 | 기획서 "관리자 규칙"이 허용하는 태그가 이 셋뿐이다 |
| 지역은 서버의 M49 영문 이름을 받아 `M49SubregionName` 으로 바꾸고, 대륙은 `Continent(rawValue: m49Region)` 로 정한다 | 서버가 지역 이름을 영문 M49 로 준다 |
| 대륙 탭의 나라 수는 서버 나라 목록에서 센다. 샘플(34개국)에서는 시안의 197 대신 34 가 보인다 | `WorldStats` 에 나라 수가 없다. 실제 목록은 전체 나라를 준다 |
| 설정의 현재 앱 언어는 Domain 의 `AppLanguage.resolve(preferredLanguages:)` 로 정한다. 이 브랜치의 `matching`(Bundle 기반)과 그 테스트는 지웠다 | 같은 판정이 두 곳에 있으면 어긋난다. `resolve` 는 광둥어·지역 코드까지 다루고 `AppLanguageResolveTests` 가 덮는다. R2-1·R3-1 의 확정 결정을 이 결정으로 바꾼다 |
| 사용자가 고른 앱 언어(`AppLanguageRepository`)를 설정 화면에 연결하는 것은 기능 단계에서 한다 | 이번 범위는 화면만이다 |
| 본문의 문자 참조(`&amp;` 등)는 해석하지 않고 글자 그대로 보인다 | 관리자 미리보기(`Server/app/admin_ui/app.js` 의 `renderMarkup`)가 참조를 그대로 보여 준다. 참조를 지원하려면 서버 미리보기를 함께 고친다(R4-2) |
| 작성일은 그레고리력으로 `Date` 를 만들고 표시 달력은 지역 설정을 따른다 | `LocalDate` 는 그레고리력 날짜다. 불력·일본력 기기에서 연도가 틀리지 않게 한다(R4-1) |
| 수치가 없으면(`stats == nil`) 출처 표기와 "모든 수치는 추정치입니다"도 숨긴다 | 보여 주는 수치가 없는데 수치 안내가 남는다(R4-7) |
| 주요 종교는 서버의 `CountryStats.primaryReligion` 을 쓰고 `ReligionBreakdown` 은 칸 묶기만 한다 | 앱에서 읽는 곳이 없어졌고 동률일 때 서버와 고르는 순서가 같다는 보장이 없다(R4-6) |
| 테스트는 워크스페이스 스킴에서 언어 ko, 지역 KR 로 돌린다 | 문구 테스트가 원문(한국어)을 단정한다. 번역을 넣은 뒤에도 시뮬레이터·CI 언어에 따라 깨지지 않게 한다(R5-1) |
| 출처 줄·Joshua Project 표기가 모두 없으면 꼬리글 영역을 여백까지 비운다 | 빈 여백만 남는다(R5-3) |
| Joshua Project 주소와 표기는 CountryProfile 의 `ExternalLink`·`JoshuaProjectAttribution` 한 곳에 둔다. MyPrayer·Settings 도 CountryProfile 에 의존한다 | 같은 상수가 세 곳에 있었다(R1-15). feature → CountryProfile 의존은 규칙상 허용이다 |

## 라운드 이력

### 1라운드

- 리뷰 기준 스냅샷: `ef51241ace11a7964350c9abe8f26c45885f4119`

| 항목 | 처리 | 이유 |
| --- | --- | --- |
| R1-1 기도 버튼 되돌리기 | 반영 | 호출부 `isPrayed = true`, 기도 후 버튼 `.disabled(true)` |
| R1-2 편집 모드 갇힘 | 반영 | `isReordering` 으로 편집 모드와 '완료' 버튼 조건을 맞췄다 |
| R1-3 알림 시간 인덱스 id | 반영 | `ReminderTime`(UUID id)과 `ForEach($times)`, id 로 삭제 |
| R1-4 작은 글자 대비 | 반영 | `accentTint` 를 밝히고 `textSecondary / accentTint` 대비 쌍 등록, 작은 글자 `onAccent`, "기준:" 은 `textSecondary` |
| R1-5 `CountrySection` 테스트 | 반영 | `CountrySectionTests` 3개. 이름은 나라마다 한 번만 구하게 바꿨다 |
| R1-6 정렬 동률 테스트 | 반영 | `PrayedCountrySortTests` 2개 |
| R1-7 언어 판정 | 반영 | 순수 함수 `AppLanguage.matching(_:)`(최대 식별자로 문자 체계를 채워 비교)와 테스트. `zh-TW` 가 번체로 맞는다 |
| R1-8 만 단위 표기 테스트 | 반영 | `count(_:locale:)`, `ko_KR` 리터럴 단정("48.7만", "34.2억") |
| R1-9 막대 폭 계산 | 반영 | 순수 함수 `ReligionBarLayout.widths` 와 테스트 4개 |
| R1-10 고정 순서 계산 | 반영 | 순수 함수 `PinnedOrder.reorder` 와 테스트 2개 |
| R1-11 동어반복 테스트 | 반영 | locale 주입, 리터럴 단정 |
| R1-12 0.95~1% 표기 | 반영 | 반올림한 값으로 분기. 0.96 → "1%" |
| R1-13 스크롤마다 본문 재계산 | 반영 | 색인 위치 상태를 `IndexBarOverlay` 로 옮기고, `sections` 는 본문에서 한 번만 계산 |
| R1-14 행마다 정렬 | 반영 | 한 번 정렬하고 offset 으로 구분선 판단 |
| R1-15 중복 코드 | 반영 | 국가명은 `CountryDetail.displayName`, 주소·표기는 CountryProfile 한 곳 |
| R1-16 서체 직접 지정 | 반영 | 수치 토큰 4개와 `footnote` 를 `TypographyTokens` 에 더했다(크기 순서 테스트 포함) |
| R1-17 상세 핀 초기값 | 반영 | `CountryDetailView(detail:isInitiallyPinned:router:)`. App 은 샘플 고정 목록으로 넘긴다 |
| R1-18 문단 id 충돌 | 반영 | `enumerated()` offset |
| R1-19 기록 없음 화면 | 반영 | 사용자 결정으로 빈 상태 문구 |
| R1-20 검색 중 개수 | 반영 | 사용자 결정으로 "검색 결과 N개국" |
| R1-21 라틴 색인 넘침 | 보류 | 번역 단계 항목. deferred-fixes 에 기록 |
| R1-22 다크 종교 색 미룸 항목 | 기각 | 사용자가 지금 값으로 확정했다(확정 결정 참조) |
| R1-23 계획과 다른 곳 기록 | 반영 | 이 문서의 확정 결정에 옮겼다 |
| (리뷰 밖) 딥링크 UI 테스트 | 반영 | `AllEndsSmokeUITests` 가 자리표시 상세의 나라 코드("KR")를 찾고 있어 10단계 이후 실패했다. 한국어 국가명을 찾게 고쳤다 |

### 2라운드

- 리뷰 기준 스냅샷: `47279cce172921aa7a66aef473ca346876340f31`

| 항목 | 처리 | 이유 |
| --- | --- | --- |
| R2-1 앱 언어 판정 기준 | 반영 | `matching(_ preferences: [String])` + `Bundle.preferredLocalizations`. 지원 언어가 없을 때 그 함수의 첫 후보는 버리고 대체 언어로 간다. `["de-DE", "ko-KR"]` → 한국어, `["fr-FR", "en-US"]` → 프랑스어 테스트 추가, 기존 7개 입력 통과 |
| R2-2 새 분기 테스트 | 반영 | `WorldListState` 와 `WorldListStateTests` 6개(고정 1개/2개, 편집 아님, 공백/글자 검색어) |
| R2-3 편집 상태 남음 | 반영 | `onChange(of: isReordering)` 에서 끈다. `unpin` 의 정리 코드는 여기로 합쳤다 |
| R2-4 접근성 글자 크기 줄바꿈 | 반영 | 접근성 크기에서는 `VStackLayout` 으로 쌓는다. 미리보기 "접근성 글자 크기" 추가 |
| R2-5 기도 후 버튼 의미 | 반영 | `PrayedBadge`(정적 글자, `.isStaticText`) |
| R2-6 `visibleISO2s` 반복 계산 | 반영 | 본문 첫 줄에서 한 번 구하고 고정 목록·섹션·개수에 인자로 넘긴다 |

### 3라운드

- 리뷰 기준 스냅샷: `82f0852e2975f41545e8ff951bce5133cdfc240b`

| 항목 | 처리 | 이유 |
| --- | --- | --- |
| R3-1 언어 판정 가드 | 반영 | 가드를 빼고 Bundle 결과를 그대로 쓴다. `("yue-Hant-HK", .traditionalChinese)` 테스트 추가, `["de"]`·`["ja-JP"]` → 대체 언어 테스트도 통과 |
| R3-2 배지 VoiceOver | 반영(일부 보류) | 체크 아이콘 `.accessibilityHidden(true)`. 기도 완료 안내(`AccessibilityNotification.Announcement`)는 기도를 저장하는 기능 단계 항목으로 deferred-fixes 에 기록 |
| R3-3 `movePinned` 재계산 | 반영 | 본문의 `visiblePinned` 를 넘긴다 |

### `main` 병합(2026-11-29)

- 병합한 `main`: `e530bc2` (서버 통신 계층 #5)
- 충돌: Domain 엔티티 4개(`CountryDetail`·`CountrySummary`·`Religion`·`ReligionShare`)는 `main` 쪽을 쓰고, `Module.swift` 는 `.countryProfile` 과 `.core("Persistence")` 를 모두 등록했다.
- 화면을 `main` 모델로 옮긴 내용은 확정 결정에 적었다. 새 테스트 `CountryBodyTextTests` 4개.
- 병합 전부터 있던 문제 하나를 함께 고쳤다: `PrayedCountrySortTests` 가 Domain 을 import 하는데 MyPrayer 테스트 의존에 Domain 이 없어 `tuist inspect dependencies --only implicit` 가 실패했다.

### 4라운드

- 리뷰 기준 스냅샷: `190c854c06688d0a53eb269143769a8058b31666`

| 항목 | 처리 | 이유 |
| --- | --- | --- |
| R4-1 작성일 달력 | 반영 | `SourceLine.formattedDate(_:locale:)`(그레고리력으로 만들고 locale 달력으로 표시), `th_TH` → "2569" 테스트 |
| R4-2 문자 참조 | 반영 | 참조 해석을 지우고 테스트 기대값을 바꿨다. 결정 기록에 남겼다 |
| R4-3 출처 줄 분기 | 반영 | `SourceLine.text(sources:date:)` 와 4가지 경우 테스트 |
| R4-4 지역 줄 분기 | 반영 | `RegionLine.text(subregion:continent:)` 와 테스트 4개(모르는 이름 포함) |
| R4-5 지도 배율 분기 | 반영 | `MapImageURL.preferred(_:scale:)` 와 테스트 4개 |
| R4-6 쓰지 않는 `primary` | 반영 | `ReligionBreakdown.primary` 와 그 테스트를 지웠다 |
| R4-7 표기 두 갈래 | 반영(일부 보류) | `stats == nil` 이면 표기·추정치 안내를 숨긴다. 표기 출처 통일은 deferred-fixes |
| R4-8 영어 본문 VoiceOver 언어 | 보류 | 기능 단계 항목으로 deferred-fixes 에 기록 |
| R4-9 빈 데이터 미리보기 | 반영 | `CountryProfileView` 미리보기 "수치 없음", "본문 없음" |
| (리뷰 밖) CountryProfile 테스트 의존 | 반영 | 새 표시 함수 테스트가 Domain 을 import 해 implicit 의존 검사에 걸렸다. 테스트 의존에 Domain 을 더했다 |

### 5라운드

- 리뷰 기준 스냅샷: `35bda25db02c45c0a172936e23a9d11758f4deab`

| 항목 | 처리 | 이유 |
| --- | --- | --- |
| R5-1 테스트 언어 | 반영 | `Scheme.workspace()` 테스트 액션에 `language: "ko"`, `region: "KR"` |
| R5-2 시간대 경계 | 반영 | `formattedDate(_:locale:timeZone:)` 로 시간대를 주입하고, 만들 때와 쓸 때 같은 시간대를 쓴다. UTC+14·UTC−12 에서 "2026. 11. 26." 테스트 |
| R5-3 빈 꼬리글 여백 | 반영 | 보여 줄 글이 없으면 `CountrySourceFooter` 가 여백 없이 비운다. 여백을 footer 안으로 옮겼다 |
| R5-4 결정 표 칸 수 | 반영 | 앱 언어 판정 행을 두 칸으로 고치고 "대체됨" 표시 |

