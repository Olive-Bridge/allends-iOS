//
//  Snapshot.swift
//  Data
//

import Domain

/// 저장본 봉투. 저장한 기기 현지 날짜를 함께 담아 파일 시각 없이 오래된 것을 정리한다.
///
/// `Payload` 는 Data 의 저장용 DTO(`…Snapshot`)다. 생성 타입이나 도메인 타입을 직접 저장하지 않아
/// 그쪽이 바뀌어도 저장 형식이 흔들리지 않는다. DTO 를 바꿀 때는 키 이름에 버전을 붙인다(`SnapshotKey`).
struct Snapshot<Payload: Codable & Sendable>: Codable, Sendable {
    let savedOn: LocalDate
    let payload: Payload
}
