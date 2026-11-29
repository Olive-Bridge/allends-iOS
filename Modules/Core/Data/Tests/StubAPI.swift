//
//  StubAPI.swift
//  DataTests
//

import Networking
import os
import Testing

/// operation 마다 정한 처리기를 부르는 `APIProtocol`. Data 테스트끼리만 쓰므로 Testing 모듈로 빼지 않는다.
///
/// 처리기를 정하지 않은 operation 이 불리면 기록 후 실패한다. 불린 operation 과 입력은 순서대로 남는다.
/// 명세에 operation 이 늘면 여기에도 메서드가 늘어난다.
final class StubAPI: APIProtocol {
    typealias Handler<Input, Output> = @Sendable (Input) async throws -> Output

    private let today: Handler<Operations.GetToday.Input, Operations.GetToday.Output>?
    private let countries: Handler<Operations.ListCountries.Input, Operations.ListCountries.Output>?
    private let country: Handler<Operations.GetCountry.Input, Operations.GetCountry.Output>?
    private let world: Handler<Operations.GetWorld.Input, Operations.GetWorld.Output>?
    private let config: Handler<Operations.GetConfig.Input, Operations.GetConfig.Output>?
    private let report: Handler<Operations.CreateReport.Input, Operations.CreateReport.Output>?
    private let calls = OSAllocatedUnfairLock<[Call]>(initialState: [])

    enum Call: Equatable, Sendable {
        case getToday(date: String)
        case listCountries
        case getCountry(iso2: String, lang: String)
        case getWorld
        case getConfig
        case createReport
    }

    init(
        today: Handler<Operations.GetToday.Input, Operations.GetToday.Output>? = nil,
        countries: Handler<Operations.ListCountries.Input, Operations.ListCountries.Output>? = nil,
        country: Handler<Operations.GetCountry.Input, Operations.GetCountry.Output>? = nil,
        world: Handler<Operations.GetWorld.Input, Operations.GetWorld.Output>? = nil,
        config: Handler<Operations.GetConfig.Input, Operations.GetConfig.Output>? = nil,
        report: Handler<Operations.CreateReport.Input, Operations.CreateReport.Output>? = nil
    ) {
        self.today = today
        self.countries = countries
        self.country = country
        self.world = world
        self.config = config
        self.report = report
    }

    /// 불린 순서대로의 호출.
    var recordedCalls: [Call] {
        calls.withLock { $0 }
    }

    func getToday(_ input: Operations.GetToday.Input) async throws -> Operations.GetToday.Output {
        try await handle(today, input, call: .getToday(date: input.query.date))
    }

    func listCountries(_ input: Operations.ListCountries.Input) async throws -> Operations.ListCountries.Output {
        try await handle(countries, input, call: .listCountries)
    }

    func getCountry(_ input: Operations.GetCountry.Input) async throws -> Operations.GetCountry.Output {
        try await handle(country, input, call: .getCountry(iso2: input.path.iso2, lang: input.query.lang.rawValue))
    }

    func getWorld(_ input: Operations.GetWorld.Input) async throws -> Operations.GetWorld.Output {
        try await handle(world, input, call: .getWorld)
    }

    func getConfig(_ input: Operations.GetConfig.Input) async throws -> Operations.GetConfig.Output {
        try await handle(config, input, call: .getConfig)
    }

    func createReport(_ input: Operations.CreateReport.Input) async throws -> Operations.CreateReport.Output {
        try await handle(report, input, call: .createReport)
    }

    func getHealth(_: Operations.GetHealth.Input) async throws -> Operations.GetHealth.Output {
        Issue.record("이 테스트는 getHealth 를 호출하지 않아야 한다")
        throw UnexpectedCall()
    }

    private func handle<Input, Output>(
        _ handler: Handler<Input, Output>?,
        _ input: Input,
        call: Call
    ) async throws -> Output {
        calls.withLock { $0.append(call) }
        guard let handler else {
            Issue.record("이 테스트는 \(call) 를 호출하지 않아야 한다")
            throw UnexpectedCall()
        }
        return try await handler(input)
    }
}

private struct UnexpectedCall: Error {}
