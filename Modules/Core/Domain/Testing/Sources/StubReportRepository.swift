//
//  StubReportRepository.swift
//  DomainTesting
//

import Domain
import Foundation
import os

/// 정해 둔 결과를 돌려주는 `ReportRepository`. 성공하면 `now` 를 마지막 전송 시각으로 남긴다.
///
/// `hold()` 를 부르면 `release()` 까지 `submit` 이 끝나지 않는다. 보내는 중의 상태(중복 탭)를 검사할 때 쓴다.
/// 풀려난 뒤 호출한 작업이 취소돼 있으면 URLSession 처럼 `.network` 로 실패한다.
/// `lastSentAt` 이 동기 요구 사항이라 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class StubReportRepository: ReportRepository {
    private struct Values {
        var result: Result<Void, ReportError>
        var lastSentAt: Date?
        var submitted: [ReportDraft] = []
        var isHolding = false
        var held: [CheckedContinuation<Void, Never>] = []
        var submissionWaiters: [(count: Int, continuation: CheckedContinuation<Void, Never>)] = []
    }

    private let values: OSAllocatedUnfairLock<Values>
    private let now: @Sendable () -> Date

    public init(
        result: Result<Void, ReportError> = .success(()),
        lastSentAt: Date? = nil,
        now: @escaping @Sendable () -> Date
    ) {
        values = OSAllocatedUnfairLock(initialState: Values(result: result, lastSentAt: lastSentAt))
        self.now = now
    }

    /// `submit` 으로 받은 신고. 순서대로 쌓인다.
    public var submitted: [ReportDraft] {
        values.withLock { $0.submitted }
    }

    public func setResult(_ result: Result<Void, ReportError>) {
        values.withLock { $0.result = result }
    }

    /// 다음 `submit` 부터 `release()` 까지 끝나지 않게 한다.
    public func hold() {
        values.withLock { $0.isHolding = true }
    }

    /// 붙잡아 둔 `submit` 을 모두 끝낸다.
    public func release() {
        let held = values.withLock { values in
            values.isHolding = false
            defer { values.held = [] }
            return values.held
        }
        held.forEach { $0.resume() }
    }

    /// `submit` 이 `count` 번 불릴 때까지 기다린다.
    public func waitForSubmissions(count: Int) async {
        await withCheckedContinuation { continuation in
            let isReady = values.withLock { values in
                guard values.submitted.count < count else {
                    return true
                }
                values.submissionWaiters.append((count, continuation))
                return false
            }
            if isReady {
                continuation.resume()
            }
        }
    }

    public func submit(_ draft: ReportDraft) async throws(ReportError) {
        // 붙잡을 때는 기다리는 쪽을 깨우기 전에 붙잡아 둔다. 그래야 깨어난 테스트가 곧바로 `release()` 해도 놓치지 않는다.
        if values.withLock({ $0.isHolding }) {
            await withCheckedContinuation { continuation in
                record(draft, holding: continuation)
            }
            if Task.isCancelled {
                throw .network
            }
        } else {
            record(draft, holding: nil)
        }
        let sentAt = now()
        let result = values.withLock { values in
            if case .success = values.result {
                values.lastSentAt = sentAt
            }
            return values.result
        }
        try result.get()
    }

    public func lastSentAt() -> Date? {
        values.withLock { $0.lastSentAt }
    }

    private func record(_ draft: ReportDraft, holding continuation: CheckedContinuation<Void, Never>?) {
        let ready = values.withLock { values in
            values.submitted.append(draft)
            if let continuation {
                values.held.append(continuation)
            }
            let count = values.submitted.count
            let ready = values.submissionWaiters.filter { $0.count <= count }.map(\.continuation)
            values.submissionWaiters.removeAll { $0.count <= count }
            return ready
        }
        ready.forEach { $0.resume() }
    }
}
