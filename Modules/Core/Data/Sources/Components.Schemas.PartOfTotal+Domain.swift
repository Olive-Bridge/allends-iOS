//
//  Components.Schemas.PartOfTotal+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.PartOfTotal {
    /// 나라 상세와 세계 현황이 함께 쓴다. 비율을 해석하지 못하면 `nil` 이고, 부르는 쪽이 기능별 에러로 바꾼다.
    func toDomain() -> Domain.PartOfTotal? {
        guard let percent = ServerValueParser.decimal(pct) else {
            return nil
        }
        return Domain.PartOfTotal(part: part, total: total, percent: percent)
    }
}
