//
//  RemoteReportRepositoryTests.swift
//  DataTests
//

@testable import Data
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import Networking
import os
import PersistenceTesting
import Testing

@Suite("RemoteReportRepository")
struct RemoteReportRepositoryTests {
    private let reporter = SpyDiagnosticReporter()
    private let settings = InMemoryKeyValueStore()
    private let clock = TestClock()
    private static let device = ReportDevice(appVersion: "1.0.0", osVersion: "17.5", deviceModel: "iPhone17,1")

    @Test("내용과 앱·기기 정보, 앱 언어를 함께 보낸다")
    func submit_sendsDraftWithDeviceAndLanguage() async throws {
        let recorder = OSAllocatedUnfairLock<Components.Schemas.ReportIn?>(initialState: nil)
        let api = StubAPI(report: { input in
            if case let .json(body) = input.body {
                recorder.withLock { $0 = body }
            }
            return Self.created()
        })
        let repository = makeRepository(api: api, language: .traditionalChinese)

        try await repository.submit(ReportDraft(category: .wrongInfo, iso2: "KR", body: "  인구 수가 틀렸어요  "))

        #expect(recorder.withLock { $0 } == Components.Schemas.ReportIn(
            category: .wrongInfo,
            iso2: "KR",
            body: "인구 수가 틀렸어요",
            appVersion: "1.0.0",
            osVersion: "17.5",
            deviceModel: "iPhone17,1",
            lang: .zhHant
        ))
    }

    @Test("성공하면 보낸 시각을 남긴다")
    func submit_created_recordsSentAt() async throws {
        clock.advance(by: 1000)
        let repository = makeRepository(api: StubAPI(report: { _ in Self.created() }))

        try await repository.submit(Self.draft)

        #expect(repository.lastSentAt() == Date(timeIntervalSince1970: 1000))
    }

    @Test("보낸 적이 없으면 마지막 전송 시각이 없다")
    func lastSentAt_neverSent_isNil() {
        let repository = makeRepository(api: StubAPI())

        #expect(repository.lastSentAt() == nil)
    }

    @Test("422 는 보고하고 invalid")
    func submit_validationFailed_reportsAndThrowsInvalid() async {
        let response = RepositoryTestSupport.errorBody(code: "VALIDATION_FAILED")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 422, response) }))

        await #expect(throws: ReportError.invalid) {
            try await repository.submit(Self.draft)
        }
        #expect(reporter.reported.map(\.summary) == ["ServerError(422 VALIDATION_FAILED)"])
    }

    @Test("429 는 보고하지 않고 rateLimited")
    func submit_rateLimited_throwsRateLimited() async {
        let response = RepositoryTestSupport.errorBody(code: "RATE_LIMITED")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 429, response) }))

        await #expect(throws: ReportError.rateLimited) {
            try await repository.submit(Self.draft)
        }
        #expect(reporter.reported.isEmpty)
    }

    @Test("코드가 달라도 429 면 rateLimited")
    func submit_status429WithOtherCode_throwsRateLimited() async {
        let response = RepositoryTestSupport.errorBody(code: "HTTP_ERROR")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 429, response) }))

        await #expect(throws: ReportError.rateLimited) {
            try await repository.submit(Self.draft)
        }
    }

    @Test("429 가 아니어도 코드가 RATE_LIMITED 면 rateLimited")
    func submit_rateLimitedCodeWithOtherStatus_throwsRateLimited() async {
        let response = RepositoryTestSupport.errorBody(code: "RATE_LIMITED")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 403, response) }))

        await #expect(throws: ReportError.rateLimited) {
            try await repository.submit(Self.draft)
        }
    }

    @Test("마지막 전송 시각을 읽지 못하면 보고하고 nil")
    func lastSentAt_corruptedValue_reportsAndReturnsNil() {
        let corrupted = InMemoryKeyValueStore(values: ["lastReportSentAt": Data("x".utf8)])
        let repository = RemoteReportRepository(
            client: StubAPI(),
            settings: corrupted,
            device: Self.device,
            languages: StubAppLanguageRepository(language: .korean),
            now: { Date(timeIntervalSince1970: 0) },
            reporter: reporter
        )

        #expect(repository.lastSentAt() == nil)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("실패하면 보낸 시각을 남기지 않는다")
    func submit_failure_doesNotRecordSentAt() async {
        let response = RepositoryTestSupport.errorBody(code: "RATE_LIMITED")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 429, response) }))

        _ = try? await repository.submit(Self.draft)

        #expect(repository.lastSentAt() == nil)
    }

    @Test("5xx 는 보고하지 않고 server")
    func submit_serverFailure_throwsServer() async {
        let response = RepositoryTestSupport.errorBody(code: "NOT_CONFIGURED")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 503, response) }))

        await #expect(throws: ReportError.server) {
            try await repository.submit(Self.draft)
        }
        #expect(reporter.reported.isEmpty)
    }

    @Test("예상 밖 4xx 는 보고하고 server")
    func submit_unexpectedRejection_reportsAndThrowsServer() async {
        let response = RepositoryTestSupport.errorBody(code: "HTTP_ERROR")
        let repository = makeRepository(api: StubAPI(report: { _ in .default(statusCode: 415, response) }))

        await #expect(throws: ReportError.server) {
            try await repository.submit(Self.draft)
        }
        #expect(reporter.reported.map(\.summary) == ["ServerError(415 HTTP_ERROR)"])
    }

    @Test("네트워크 실패는 network")
    func submit_transportFailure_throwsNetwork() async {
        let error = RepositoryTestSupport.clientError(URLError(.timedOut), operationID: "createReport")
        let repository = makeRepository(api: StubAPI(report: { _ in throw error }))

        await #expect(throws: ReportError.network) {
            try await repository.submit(Self.draft)
        }
    }

    private static let draft = ReportDraft(category: .appProblem, iso2: nil, body: "버튼이 눌리지 않아요")

    private static func created() -> Operations.CreateReport.Output {
        .created(.init(body: .json(.init(id: 1))))
    }

    private func makeRepository(api: StubAPI, language: AppLanguage = .korean) -> RemoteReportRepository {
        let clock = clock
        return RemoteReportRepository(
            client: api,
            settings: settings,
            device: Self.device,
            languages: StubAppLanguageRepository(language: language),
            now: { clock.now },
            reporter: reporter
        )
    }
}
