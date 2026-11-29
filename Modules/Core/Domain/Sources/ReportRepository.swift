//
//  ReportRepository.swift
//  Domain
//

import Foundation

/// 오류 신고를 서버로 보내고, 마지막으로 보낸 시각을 기억한다.
///
/// 앱 버전·iOS 버전·기기 모델·앱 언어는 구현이 붙인다. 화면은 사용자가 쓴 내용만 넘긴다.
public protocol ReportRepository: Sendable {
    /// 신고를 보낸다. 성공하면 보낸 시각을 기기에 남긴다.
    func submit(_ draft: ReportDraft) async throws(ReportError)
    /// 마지막으로 보낸 시각. 보낸 적이 없거나 읽지 못하면 `nil`.
    func lastSentAt() -> Date?
}
