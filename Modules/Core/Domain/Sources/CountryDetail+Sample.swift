//
//  CountryDetail+Sample.swift
//  Domain
//

#if DEBUG
    import Foundation

    /// 서버 데이터의 대역이다. 본문과 수치는 UI 문구가 아니므로 문자열 카탈로그에 넣지 않는다
    /// (계획 문서 docs/plans/2026-11-29-view-implementation.md 의 "샘플 본문의 문자열 리터럴").
    /// Debug 빌드에만 있다(미리보기·데모 앱·테스트용). Release 앱에는 들어가지 않는다.
    public extension CountryDetail {
        /// 대한민국. 디자인 시안 `Main` 대지의 값이다. 본문은 서버 형식(`<b>`, `<br>`)을 따른다.
        static let sample = CountryDetail(
            iso2: "KR",
            m49Region: Continent.asia.rawValue,
            m49Subregion: "eastern_asia",
            stats: CountryStats(
                population: 51_530_000,
                unreachedPopulation: PartOfTotal(
                    part: 487_000,
                    total: 51_530_000,
                    percent: Decimal(string: "0.9") ?? 0
                ),
                unreachedGroups: PartOfTotal(part: 13, total: 30, percent: Decimal(string: "43.3") ?? 0),
                primaryReligion: .nonreligious,
                religions: [
                    ReligionShare(religion: .christianity, percent: Decimal(string: "29.9") ?? 0),
                    ReligionShare(religion: .nonreligious, percent: Decimal(string: "46.5") ?? 0),
                    ReligionShare(religion: .buddhism, percent: Decimal(string: "15.5") ?? 0),
                    ReligionShare(religion: .other, percent: Decimal(string: "8.1") ?? 0),
                ],
                fetchedAt: SampleDate.make(year: 2026, month: 11, day: 26)
            ),
            content: CountryContent(
                language: .korean,
                body: sampleBody,
                prayers: [
                    "한국교회가 말과 삶이 일치하는 모습으로 사회의 신뢰를 회복하도록",
                    "종교 없이 살아가는 청년 세대가 복음을 듣고 예수님을 만나도록",
                    "고통과 차별 속에 있는 이주민 이웃들이 교회의 환대를 경험하고 복음을 듣도록",
                    "다음 세대가 이 땅과 열방을 향한 부르심에 응답하도록",
                    "이주민 사역자들이 지치지 않고, 제자가 된 이주민들이 본국의 선교사로 세워지도록",
                ],
                writtenOn: SampleDate.localDate(year: 2026, month: 11, day: 26),
                reviewedOn: nil
            ),
            sources: ["한국리서치(2025)", "기독교윤리실천운동(2026)", "국가데이터처(2026.7)", "ACN(2025)", "KWMA 외"],
            photo: nil,
            map: CountryMap(base: [:], highlight: [:]),
            attribution: DataAttribution(text: "Data provided by Joshua Project", url: SampleDate.joshuaProjectURL)
        )

        /// 샘플 목록. 국가 상세가 iso2 로 찾는다.
        static let samples: [CountryDetail] = [sample]

        /// `iso2` 의 샘플. 없으면 대한민국 샘플에 그 iso2 를 넣은 값이다.
        static func sample(iso2: String) -> CountryDetail {
            samples.first { $0.iso2 == iso2 } ?? sample.replacingISO2(iso2)
        }

        /// 다른 값은 그대로 두고 `iso2` 만 바꾼 사본.
        func replacingISO2(_ iso2: String) -> CountryDetail {
            CountryDetail(
                iso2: iso2,
                m49Region: m49Region,
                m49Subregion: m49Subregion,
                stats: stats,
                content: content,
                sources: sources,
                photo: photo,
                map: map,
                attribution: attribution
            )
        }

        private static let sampleBody = [
            "<b>지금 대한민국은</b><br>대한민국은 종교의 자유가 보장된 나라입니다. 지금 이 땅에서는 종교 없이 사는 사람이 절반을 넘고, "
                + "세계 곳곳에서 온 이웃은 점점 늘고 있습니다.",
            "<b>종교 없는 사회와 교회의 신뢰</b><br>특히 청년 대부분은 종교가 없습니다. 그 사이 교회는 신뢰를 잃어, "
                + "국민 넷 중 셋이 교회를 믿지 못한다고 답합니다. 사람들은 교회가 신뢰를 되찾으려면 윤리적인 삶이 필요하다고 말합니다.",
            "<b>우리 곁에 온 이웃들</b><br>농촌과 산업 현장에서 일하는 이주노동자 가운데는 복음이 거의 전해지지 않은 종족 출신도 있습니다. "
                + "이들 중 많은 이가 산업재해와 열악한 환경 속에서 일하고 있습니다.",
            "<b>그럼에도 일어나는 일</b><br>한국 선교는 다음세대와 이주민을 새로운 선교 영역으로 삼았습니다. 이주민 사역자들은 이웃을 돕는 데서 "
                + "나아가 이주민을 제자로 세우고, 본국에 보낼 선교사로 세우는 길을 찾고 있습니다.",
        ].joined(separator: "<br><br>")
    }
#endif
