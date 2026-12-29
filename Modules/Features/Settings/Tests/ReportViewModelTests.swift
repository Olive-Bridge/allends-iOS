//
//  ReportViewModelTests.swift
//  SettingsTests
//

import Domain
import DomainTesting
import Foundation
import os
@testable import Settings
import Testing

@MainActor
@Suite("ReportViewModel")
struct ReportViewModelTests {
    private let clock = TestClock()
    private let sentNotice = ReportSentNotice()
    private let validBody = "버튼이 눌리지 않아요"

    @Test("내용 길이 경계에서 보낼 수 있는지", arguments: [(9, false), (10, true), (1000, true), (1001, false)])
    func canSubmit_lengthBoundary(length: Int, expected: Bool) {
        let viewModel = makeViewModel()
        viewModel.category = .appProblem
        viewModel.content = String(repeating: "가", count: length)

        #expect(viewModel.canSubmit == expected)
    }

    @Test("1~9자면 짧다는 안내를 띄우고 10자부터 띄우지 않는다", arguments: [(1, true), (9, true), (10, false)])
    func isBodyTooShort_lengthBoundary(length: Int, expected: Bool) {
        let viewModel = makeViewModel()
        viewModel.content = String(repeating: "가", count: length)

        #expect(viewModel.isBodyTooShort == expected)
    }

    @Test("공백만 있으면 0자이고 짧다는 안내도 없다")
    func content_whitespaceOnly_isZeroLength() {
        let viewModel = makeViewModel()
        viewModel.content = "   \n  "

        #expect(viewModel.bodyLength == 0)
        #expect(!viewModel.isBodyTooShort)
    }

    @Test("종류를 고르지 않으면 보낼 수 없다")
    func canSubmit_noCategory_isFalse() {
        let viewModel = makeViewModel()
        viewModel.content = validBody

        #expect(!viewModel.canSubmit)
    }

    @Test("앱 문제로 바꾸면 고른 나라를 지운다")
    func category_changedToAppProblem_clearsCountry() {
        let viewModel = makeViewModel()
        viewModel.category = .wrongInfo
        viewModel.iso2 = "KR"

        viewModel.category = .appProblem

        #expect(viewModel.iso2 == nil)
    }

    @Test("잘못된 정보는 고른 나라와 함께 보낸다")
    func submit_wrongInfo_sendsCountry() async {
        let reports = makeReports()
        let viewModel = makeViewModel(reports: reports)
        viewModel.category = .wrongInfo
        viewModel.iso2 = "KR"
        viewModel.content = validBody

        await viewModel.submit()

        #expect(reports.submitted == [ReportDraft(category: .wrongInfo, iso2: "KR", body: validBody)])
    }

    @Test("성공하면 보냈다고 표시하고 쿨다운에 들어간다")
    func submit_success_marksSentAndCoolsDown() async {
        let viewModel = makeFilledViewModel(reports: makeReports())

        await viewModel.submit()

        #expect(viewModel.didSend)
        #expect(viewModel.isCoolingDown)
        #expect(!viewModel.canSubmit)
    }

    @Test("성공하면 설정 화면에 보냈다고 남긴다")
    func submit_success_postsSentNotice() async {
        let viewModel = makeFilledViewModel(reports: makeReports())

        await viewModel.submit()

        #expect(sentNotice.take())
    }

    @Test("실패하면 설정 화면에 남기지 않는다")
    func submit_failure_doesNotPostSentNotice() async {
        let viewModel = makeFilledViewModel(reports: makeReports(result: .failure(.server)))

        await viewModel.submit()

        #expect(!sentNotice.take())
    }

    @Test("보내는 중에 화면 작업이 취소돼도 요청은 끝까지 가서 보낸 것으로 남는다")
    func submit_outerTaskCancelled_stillCompletes() async {
        let reports = makeReports()
        reports.hold()
        let viewModel = makeFilledViewModel(reports: reports)

        let task = Task { await viewModel.submit() }
        await reports.waitForSubmissions(count: 1)
        task.cancel()
        reports.release()
        await task.value

        #expect(viewModel.didSend)
        #expect(viewModel.failure == nil)
    }

    @Test("쿨다운 기다리기는 시계로 끝을 다시 보고 끝나면 멈춘다")
    func waitForCooldown_sleepsUntilEnd() async {
        let clock = clock
        let reports = makeReports(lastSentAt: clock.now)
        let viewModel = makeFilledViewModel(reports: reports, sleep: { clock.advance(by: $0) })

        await viewModel.waitForCooldown()

        #expect(!viewModel.isCoolingDown)
        #expect(viewModel.canSubmit)
    }

    @Test("기다리는 중에 기기 시각을 과거로 돌려 보낸 시각보다 이르게 되면 쿨다운이 바로 끝난다")
    func waitForCooldown_clockMovedBeforeSentAt_endsImmediately() async {
        let clock = clock
        let sleeps = OSAllocatedUnfairLock(initialState: 0)
        let reports = makeReports(lastSentAt: clock.now)
        let viewModel = makeFilledViewModel(reports: reports, sleep: { _ in
            sleeps.withLock { $0 += 1 }
            // 기기 시각을 한 시간 과거로 돌린 것처럼 옮긴다.
            clock.advance(by: -3600)
        })

        await viewModel.waitForCooldown()

        #expect(!viewModel.isCoolingDown)
        #expect(sleeps.withLock { $0 } == 1)
    }

    @Test("보낸 시각이 지금보다 미래면 쿨다운을 두지 않는다")
    func init_sentAtInFuture_hasNoCooldown() {
        let reports = makeReports(lastSentAt: clock.now.addingTimeInterval(3600))

        #expect(!makeFilledViewModel(reports: reports).isCoolingDown)
    }

    @Test("기다리다 취소되면 바로 멈추고 쿨다운은 그대로다")
    func waitForCooldown_cancelled_returnsImmediately() async {
        let calls = OSAllocatedUnfairLock(initialState: 0)
        let viewModel = makeFilledViewModel(reports: makeReports(lastSentAt: clock.now), sleep: { _ in
            calls.withLock { $0 += 1 }
            throw CancellationError()
        })

        await viewModel.waitForCooldown()

        #expect(calls.withLock { $0 } == 1)
        #expect(viewModel.isCoolingDown)
    }

    @Test("취소가 아닌 이유로 기다리지 못하면 지금 시각으로 한 번 판정하고 멈춘다")
    func waitForCooldown_otherError_reevaluatesOnceAndStops() async {
        let clock = clock
        let calls = OSAllocatedUnfairLock(initialState: 0)
        let viewModel = makeFilledViewModel(reports: makeReports(lastSentAt: clock.now), sleep: { _ in
            calls.withLock { $0 += 1 }
            clock.advance(by: ReportViewModel.cooldown)
            throw URLError(.unknown)
        })

        await viewModel.waitForCooldown()

        #expect(calls.withLock { $0 } == 1)
        #expect(!viewModel.isCoolingDown)
    }

    @Test("보낸 지 60초가 안 됐으면 보낼 수 없고, 지나면 보낼 수 있다")
    func canSubmit_cooldown_endsAfterSixtySeconds() {
        let reports = makeReports(lastSentAt: clock.now)
        let viewModel = makeFilledViewModel(reports: reports)
        let wasBlocked = !viewModel.canSubmit

        clock.advance(by: ReportViewModel.cooldown)
        viewModel.updateCooldown()

        #expect(wasBlocked)
        #expect(viewModel.canSubmit)
    }

    @Test("보내는 중에 다시 눌러도 한 번만 보낸다")
    func submit_tappedTwiceWhileSending_sendsOnce() async {
        let reports = makeReports()
        reports.hold()
        let viewModel = makeFilledViewModel(reports: reports)

        let first = Task { await viewModel.submit() }
        await reports.waitForSubmissions(count: 1)
        await viewModel.submit()
        reports.release()
        await first.value

        #expect(reports.submitted.count == 1)
    }

    @Test("실패하면 입력을 남기고 이유를 알린다")
    func submit_failure_keepsInputAndSetsFailure() async {
        let reports = makeReports(result: .failure(.rateLimited))
        let viewModel = makeFilledViewModel(reports: reports)

        await viewModel.submit()

        #expect(viewModel.failure == .rateLimited)
        #expect(viewModel.content == validBody)
        #expect(viewModel.category == .appProblem)
        #expect(!viewModel.didSend)
        #expect(viewModel.canSubmit)
    }

    @Test("같은 이유로 연달아 실패해도 실패 횟수가 늘어 매번 알린다")
    func submit_sameFailureTwice_incrementsFailureCount() async {
        let viewModel = makeFilledViewModel(reports: makeReports(result: .failure(.network)))

        await viewModel.submit()
        await viewModel.submit()

        #expect(viewModel.failureCount == 2)
    }

    @Test("실패한 뒤 다시 보내 성공하면 실패 이유를 지운다")
    func submit_retryAfterFailure_clearsFailure() async {
        let reports = makeReports(result: .failure(.network))
        let viewModel = makeFilledViewModel(reports: reports)
        await viewModel.submit()
        reports.setResult(.success(()))

        await viewModel.submit()

        #expect(viewModel.failure == nil)
        #expect(viewModel.didSend)
    }

    @Test("쓴 내용이 있으면 뒤로 갈 때 확인하고, 보낸 뒤에는 묻지 않는다")
    func hasUnsentInput_beforeAndAfterSending() async {
        let viewModel = makeFilledViewModel(reports: makeReports())
        let before = viewModel.hasUnsentInput

        await viewModel.submit()

        #expect(before)
        #expect(!viewModel.hasUnsentInput)
    }

    @Test("저장된 나라 목록을 읽는다")
    func load_readsCachedCountries() async {
        let country = CountrySummary(iso2: "KR", m49Region: "Asia", m49Subregion: "Eastern Asia")
        let countries = StubCountryRepository(cachedCountries: [country])
        let viewModel = makeViewModel(countries: countries)

        await viewModel.load()

        #expect(viewModel.countries == [country])
        #expect(await countries.refreshCountriesCount == 0)
    }

    @Test("저장된 나라 목록이 없으면 서버에서 받는다")
    func load_noCachedCountries_fetches() async {
        let country = CountrySummary(iso2: "KR", m49Region: "Asia", m49Subregion: "Eastern Asia")
        let viewModel = makeViewModel(countries: StubCountryRepository(refreshedCountries: .success([country])))

        await viewModel.load()

        #expect(viewModel.countries == [country])
    }

    @Test("나라 목록을 받지 못하면 비워 둔다")
    func load_fetchFails_staysEmpty() async {
        let viewModel = makeViewModel(countries: StubCountryRepository())

        await viewModel.load()

        #expect(viewModel.countries.isEmpty)
    }

    private func makeReports(
        result: Result<Void, ReportError> = .success(()),
        lastSentAt: Date? = nil
    ) -> StubReportRepository {
        StubReportRepository(result: result, lastSentAt: lastSentAt, now: { [clock] in clock.now })
    }

    private func makeFilledViewModel(
        reports: StubReportRepository,
        sleep: @escaping @Sendable (TimeInterval) async throws -> Void = { _ in }
    ) -> ReportViewModel {
        let viewModel = makeViewModel(reports: reports, sleep: sleep)
        viewModel.category = .appProblem
        viewModel.content = validBody
        return viewModel
    }

    private func makeViewModel(
        reports: StubReportRepository? = nil,
        countries: StubCountryRepository = StubCountryRepository(),
        sleep: @escaping @Sendable (TimeInterval) async throws -> Void = { _ in }
    ) -> ReportViewModel {
        ReportViewModel(
            reportRepository: reports ?? makeReports(),
            countryRepository: countries,
            sentNotice: sentNotice,
            now: { [clock] in clock.now },
            sleep: sleep
        )
    }
}
