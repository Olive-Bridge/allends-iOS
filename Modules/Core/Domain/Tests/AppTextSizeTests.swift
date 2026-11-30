//
//  AppTextSizeTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("AppTextSize")
struct AppTextSizeTests {
    @Test("저장 원시값은 바뀌지 않는다")
    func rawValues_areStable() {
        #expect(AppTextSize.allCases.map(\.rawValue) == ["system", "small", "standard", "large"])
    }
}
