//
//  CountryDetail.swift
//  Domain
//

/// 나라 상세(`GET /v1/countries/{iso2}`): 수치, 본문·기도제목, 출처, 사진, 지도.
public struct CountryDetail: Hashable, Sendable {
    public let iso2: String
    public let m49Region: String
    public let m49Subregion: String
    /// Joshua Project 수치. 원천과 서버 캐시가 모두 없으면 `nil`.
    public let stats: CountryStats?
    /// 본문·기도제목. 게시된 글이 없으면 `nil`.
    public let content: CountryContent?
    /// 본문의 출처 표기.
    public let sources: [String]
    /// 대표 사진. 아직 없으면 `nil`.
    public let photo: CountryPhoto?
    public let map: CountryMap
    /// 수치 출처 표기(Joshua Project).
    public let attribution: DataAttribution

    public init(
        iso2: String,
        m49Region: String,
        m49Subregion: String,
        stats: CountryStats?,
        content: CountryContent?,
        sources: [String],
        photo: CountryPhoto?,
        map: CountryMap,
        attribution: DataAttribution
    ) {
        self.iso2 = iso2
        self.m49Region = m49Region
        self.m49Subregion = m49Subregion
        self.stats = stats
        self.content = content
        self.sources = sources
        self.photo = photo
        self.map = map
        self.attribution = attribution
    }
}
