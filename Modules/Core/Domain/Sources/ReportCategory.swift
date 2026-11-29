//
//  ReportCategory.swift
//  Domain
//

/// 오류 신고의 종류. 서버 `category` 와 원시값이 같다.
public enum ReportCategory: String, CaseIterable, Sendable {
    /// 앱이 잘못 동작한다.
    case appProblem = "app_problem"
    /// 나라 정보가 틀렸다. 이때만 나라를 고를 수 있다.
    case wrongInfo = "wrong_info"
}
