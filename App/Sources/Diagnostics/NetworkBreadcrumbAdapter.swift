//
//  NetworkBreadcrumbAdapter.swift
//  AllEnds
//

import Diagnostics
import Networking

/// 끝난 요청의 요약을 breadcrumb 로 바꿔 남긴다.
///
/// Networking 은 Diagnostics 를 모르므로 조립 지점인 App 이 둘을 잇는다.
struct NetworkBreadcrumbAdapter: NetworkActivityObserving {
    private let recorder: any BreadcrumbRecording

    init(recorder: any BreadcrumbRecording) {
        self.recorder = recorder
    }

    func requestFinished(_ record: NetworkRequestRecord) {
        recorder.record(Self.breadcrumb(from: record))
    }

    /// `"GET /items 200 123ms rid=…"` 형태로 바꾼다. 실패면 status 자리에 실패 요약이 오고 level 이 `.error` 다.
    /// 경로의 나라 코드는 `:iso2` 로 바꾼다(`templatedPath(_:)`).
    ///
    /// 취소는 실패가 아니므로 `.info` 로 남긴다. Crashlytics 로그(세션당 64KB)를 에러로 채우지 않는다.
    static func breadcrumb(from record: NetworkRequestRecord) -> Breadcrumb {
        let outcome = record.statusCode.map(String.init) ?? record.failureSummary ?? Format.missing
        let requestID = record.requestID ?? Format.missing
        return Breadcrumb(
            category: Format.category,
            message: "\(record.method) \(templatedPath(record.path)) \(outcome) \(record.elapsedMilliseconds)ms rid=\(requestID)",
            level: record.failureSummary == nil || record.isCancellation ? .info : .error
        )
    }

    /// `/v1/countries/KR` 를 `/v1/countries/:iso2` 로 바꾼다.
    ///
    /// breadcrumb 는 Crashlytics 로그로 Google 에 간다. 어느 나라를 열었는지는 종교 활동과 이어질 수 있어 보내지 않는다.
    /// 오류를 찾는 데는 어느 API 였는지만 있으면 된다.
    static func templatedPath(_ path: String) -> String {
        var components = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        for index in components.indices.dropLast() where components[index] == Format.countriesSegment {
            if !components[index + 1].isEmpty {
                components[index + 1] = Format.countryPlaceholder
            }
        }
        return components.joined(separator: "/")
    }
}

private enum Format {
    static let category = "network"
    static let missing = "-"
    /// 뒤에 나라 코드가 오는 경로 조각(`/v1/countries/{iso2}`).
    static let countriesSegment = "countries"
    static let countryPlaceholder = ":iso2"
}
