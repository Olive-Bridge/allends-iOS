//
//  SingleFlightTests.swift
//  DataTests
//

@testable import Data
import os
import Testing

@Suite("SingleFlight")
struct SingleFlightTests {
    @Test("같은 키를 겹쳐 부르면 한 번만 실행하고 결과를 함께 받는다")
    func run_sameKeyOverlapping_runsOnce() async {
        let (gate, openGate) = AsyncStream<Void>.makeStream()
        let (joined, signalJoined) = AsyncStream<Void>.makeStream()
        let count = OSAllocatedUnfairLock(initialState: 0)
        let flight = SingleFlight<String, Int, Never>(onJoin: { signalJoined.yield() })
        let operation: @Sendable () async -> Int = {
            count.withLock { $0 += 1 }
            // 두 번째 호출이 합류할 때까지 붙잡아 둔다.
            for await _ in gate {
                break
            }
            return 7
        }

        let first = Task { await flight.run("KR", operation: operation) }
        let second = Task { await flight.run("KR", operation: operation) }
        for await _ in joined {
            break
        }
        openGate.yield()
        openGate.finish()

        #expect(await [first.value, second.value] == [7, 7])
        #expect(count.withLock { $0 } == 1)
    }

    @Test("끝난 뒤 다시 부르면 새로 실행한다")
    func run_afterFinish_runsAgain() async {
        let count = OSAllocatedUnfairLock(initialState: 0)
        let flight = SingleFlight<String, Int, Never>()
        let operation: @Sendable () async -> Int = {
            count.withLock { value in
                value += 1
                return value
            }
        }

        _ = await flight.run("KR", operation: operation)
        _ = await flight.run("KR", operation: operation)

        #expect(count.withLock { $0 } == 2)
    }

    @Test("실패도 함께 기다린 쪽에 그대로 전한다")
    func run_failure_isThrown() async {
        let flight = SingleFlight<String, Int, ProbeError>()

        await #expect(throws: ProbeError.failed) {
            try await flight.run("KR") { () async throws(ProbeError) -> Int in throw .failed }
        }
    }
}

private enum ProbeError: Error {
    case failed
}
