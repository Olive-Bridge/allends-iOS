//
//  AppContainerEventTrackerTests.swift
//  AllEndsTests
//

@testable import AllEnds
import os
import Testing
import Tracking

/// 이벤트 기록기를 고정한다. Analytics 를 쓰지 않으므로 어느 빌드든 로그로만 남긴다.
@MainActor
@Suite("AppContainer 이벤트 기록기 선택")
struct AppContainerEventTrackerTests {
    @Test("로그 기록기를 쓴다")
    func makeEventTracker_usesLogger() {
        let tracker = AppContainer.makeEventTracker(logger: Logger(.disabled))

        #expect(tracker is LoggerEventTracker)
    }
}
