//
//  FirebaseBootstrapTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Testing

@Suite("FirebaseBootstrap 초기화 판정")
struct FirebaseBootstrapTests {
    @Test("Release 이고 설정 파일이 있으면 모두 켠다")
    func decision_releaseWithConfigFile_configures() {
        #expect(FirebaseBootstrap.decision(isDebug: false, isRunningTests: false, hasConfigFile: true) == .configure)
    }

    @Test("Debug 이고 설정 파일이 있으면 Messaging 만 쓴다")
    func decision_debugWithConfigFile_configuresMessagingOnly() {
        #expect(
            FirebaseBootstrap.decision(isDebug: true, isRunningTests: false, hasConfigFile: true)
                == .configureMessagingOnly
        )
    }

    @Test("설정 파일이 없으면 건너뛴다", arguments: [true, false])
    func decision_withoutConfigFile_skipsMissingConfigFile(isDebug: Bool) {
        #expect(
            FirebaseBootstrap.decision(isDebug: isDebug, isRunningTests: false, hasConfigFile: false)
                == .skipMissingConfigFile
        )
    }

    @Test("테스트 실행 중이면 설정과 파일에 관계없이 건너뛴다", arguments: [true, false], [true, false])
    func decision_runningTests_skipsTests(isDebug: Bool, hasConfigFile: Bool) {
        #expect(
            FirebaseBootstrap.decision(isDebug: isDebug, isRunningTests: true, hasConfigFile: hasConfigFile)
                == .skipTests
        )
    }
}
