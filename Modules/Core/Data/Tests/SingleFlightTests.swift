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

    @Test("다른 키는 진행 중인 요청에 합류하지 않는다")
    func run_differentKey_runsSeparately() async {
        let (gate, openGate) = AsyncStream<Void>.makeStream()
        let (started, signalStarted) = AsyncStream<Void>.makeStream()
        let joins = OSAllocatedUnfairLock(initialState: 0)
        let flight = SingleFlight<String, String, Never>(onJoin: { joins.withLock { $0 += 1 } })

        // 첫 키는 붙잡아 둔다. 둘째 키가 여기에 합류하면 둘째도 끝나지 않는다.
        let held = Task {
            await flight.run("KR_ko") {
                signalStarted.yield()
                for await _ in gate {
                    break
                }
                return "ko"
            }
        }
        for await _ in started {
            break
        }
        let other = await flight.run("KR_en") { "en" }
        openGate.yield()
        openGate.finish()

        #expect(other == "en")
        #expect(await held.value == "ko")
        #expect(joins.withLock { $0 } == 0)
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
