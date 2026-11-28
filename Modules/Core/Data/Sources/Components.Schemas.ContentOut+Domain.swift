//
//  Components.Schemas.ContentOut+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.ContentOut {
    /// - Throws: 언어가 7개 밖이거나 날짜가 `yyyy-MM-dd` 가 아니면 `.invalidData`.
    func toDomain() throws(CountryError) -> CountryContent {
        guard
            let language = AppLanguage(rawValue: lang),
            let writtenOn = LocalDate(string: writtenOn)
        else {
            throw .invalidData
        }
        var reviewed: LocalDate?
        if let reviewedOn {
            guard let date = LocalDate(string: reviewedOn) else {
                throw .invalidData
            }
            reviewed = date
        }
        return CountryContent(
            language: language,
            body: body,
            prayers: prayers,
            writtenOn: writtenOn,
            reviewedOn: reviewed
        )
    }
}
