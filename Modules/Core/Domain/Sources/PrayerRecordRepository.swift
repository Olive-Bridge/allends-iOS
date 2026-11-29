//
//  PrayerRecordRepository.swift
//  Domain
//

/// 기기에 남기는 기도 기록. 서버로 보내지 않는다.
///
/// 같은 나라·같은 날짜는 한 번만 남는다. 읽기 실패는 구현이 보고하고 빈 기록으로 둔다.
public protocol PrayerRecordRepository: Sendable {
    /// 저장된 모든 기록. 순서는 정하지 않는다.
    func records() -> [PrayerRecord]
    /// `iso2` 나라를 `date` 에 기도했는지.
    func hasPrayed(iso2: String, on date: LocalDate) -> Bool
    /// `iso2` 나라를 `date` 에 기도했다고 남긴다. 이미 있으면 아무것도 하지 않는다.
    func record(iso2: String, on date: LocalDate) throws(PrayerRecordError)
}
