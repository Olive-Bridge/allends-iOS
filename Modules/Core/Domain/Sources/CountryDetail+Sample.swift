//
//  CountryDetail+Sample.swift
//  Domain
//

import Foundation

/// 서버 데이터의 대역이다. 본문과 수치는 UI 문구가 아니므로 문자열 카탈로그에 넣지 않는다
/// (계획 문서 docs/plans/2026-11-29-view-implementation.md 의 "샘플 본문의 문자열 리터럴").
/// 기능 단계에서 서버 매핑으로 바꾸고 지운다.
public extension CountryDetail {
    /// 대한민국. 디자인 시안 `Main` 대지의 값이다.
    static let sample = CountryDetail(
        iso2: "KR",
        regionName: "동아시아",
        continent: .asia,
        population: 51_530_000,
        religions: [
            ReligionShare(religion: .christianity, percent: 29.9),
            ReligionShare(religion: .nonReligious, percent: 46.5),
            ReligionShare(religion: .buddhism, percent: 15.5),
            ReligionShare(religion: .other, percent: 8.1),
        ],
        unreachedPopulation: UnreachedStat(percent: 0.9, part: 487_000, total: 51_530_000),
        unreachedPeoples: UnreachedStat(percent: 43.3, part: 13, total: 30),
        situations: [
            CountrySituation(
                title: "지금 대한민국은",
                paragraphs: [
                    "대한민국은 종교의 자유가 보장된 나라입니다. 지금 이 땅에서는 종교 없이 사는 사람이 절반을 넘고, 세계 곳곳에서 온 이웃은 점점 늘고 있습니다.",
                ]
            ),
            CountrySituation(
                title: "종교 없는 사회와 교회의 신뢰",
                paragraphs: [
                    "특히 청년 대부분은 종교가 없습니다. 그 사이 교회는 신뢰를 잃어, 국민 넷 중 셋이 교회를 믿지 못한다고 답합니다. 사람들은 교회가 신뢰를 되찾으려면 윤리적인 삶이 필요하다고 말합니다.",
                ]
            ),
            CountrySituation(
                title: "우리 곁에 온 이웃들",
                paragraphs: [
                    "농촌과 산업 현장에서 일하는 이주노동자 가운데는 복음이 거의 전해지지 않은 종족 출신도 있습니다. 이들 중 많은 이가 산업재해와 열악한 환경 속에서 일하고 있습니다.",
                ]
            ),
            CountrySituation(
                title: "그럼에도 일어나는 일",
                paragraphs: [
                    "한국 선교는 다음세대와 이주민을 새로운 선교 영역으로 삼았습니다. 이주민 사역자들은 이웃을 돕는 데서 나아가 이주민을 제자로 세우고, 본국에 보낼 선교사로 세우는 길을 찾고 있습니다.",
                ]
            ),
        ],
        prayerTopics: [
            "한국교회가 말과 삶이 일치하는 모습으로 사회의 신뢰를 회복하도록",
            "종교 없이 살아가는 청년 세대가 복음을 듣고 예수님을 만나도록",
            "고통과 차별 속에 있는 이주민 이웃들이 교회의 환대를 경험하고 복음을 듣도록",
            "다음 세대가 이 땅과 열방을 향한 부르심에 응답하도록",
            "이주민 사역자들이 지치지 않고, 제자가 된 이주민들이 본국의 선교사로 세워지도록",
        ],
        sources: "한국리서치(2025), 기독교윤리실천운동(2026), 국가데이터처(2026.7), ACN(2025), KWMA 외",
        writtenAt: SampleDate.make(year: 2026, month: 11, day: 26),
        photoURL: nil,
        mapBaseURL: nil,
        mapHighlightURL: nil
    )

    /// 샘플 목록. 국가 상세가 iso2 로 찾는다.
    static let samples: [CountryDetail] = [sample]

    /// `iso2` 의 샘플. 없으면 대한민국 샘플에 그 iso2 를 넣은 값이다.
    static func sample(iso2: String) -> CountryDetail {
        samples.first { $0.iso2 == iso2 } ?? sample.replacingISO2(iso2)
    }
}
