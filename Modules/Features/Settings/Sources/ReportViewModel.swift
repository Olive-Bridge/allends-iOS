//
//  ReportViewModel.swift
//  Settings
//

import Domain
import Foundation
import Observation

/// 오류 신고 작성 화면의 상태.
///
/// 내용 검사는 `ReportDraft` 가 서버와 같은 규칙으로 한다. 보내는 중에는 다시 보내지 않고,
/// 마지막으로 보낸 뒤 `cooldown` 동안은 보낼 수 없다. 실패하면 입력을 그대로 둔다.
@MainActor
@Observable
public final class ReportViewModel {
    /// 다시 보낼 수 있을 때까지의 시간.
    public nonisolated static let cooldown: TimeInterval = 60

    /// 신고 종류. 처음에는 고르지 않은 상태다.
    var category: ReportCategory? {
        didSet {
            if category != .wrongInfo {
                iso2 = nil
            }
        }
    }

    /// 잘못된 정보의 나라(선택).
    var iso2: String?
    /// 입력 중인 내용(정리 전).
    var content = ""
    private(set) var countries: [CountrySummary] = []
    private(set) var isSending = false
    /// 마지막 실패 이유. 다시 보내기 시작하면 지운다.
    private(set) var failure: ReportError?
    /// 실패할 때마다 1씩 는다. 같은 이유로 연달아 실패해도 화면이 매번 알리게 한다.
    private(set) var failureCount = 0
    /// 보냈으면 `true`. 화면은 이 값으로 이전 화면에 돌아간다.
    private(set) var didSend = false
    /// 다시 보낼 수 있게 되는 시각. 지났거나 보낸 적이 없으면 `nil`.
    private(set) var cooldownEndsAt: Date?

    @ObservationIgnored private let reportRepository: any ReportRepository
    @ObservationIgnored private let countryRepository: any CountryRepository
    @ObservationIgnored private let sentNotice: any ReportSentNotifying
    @ObservationIgnored private let now: @MainActor () -> Date
    @ObservationIgnored private let sleep: @Sendable (TimeInterval) async throws -> Void

    /// - Parameters:
    ///   - sentNotice: 보냈다고 남기면 돌아간 설정 화면이 토스트를 띄운다.
    ///   - now: 지금 시각. 테스트는 `TestClock` 을 넘긴다.
    ///   - sleep: 쿨다운이 끝나길 기다린다. 테스트는 시계를 옮기는 대역을 넘긴다.
    public init(
        reportRepository: any ReportRepository,
        countryRepository: any CountryRepository,
        sentNotice: any ReportSentNotifying,
        now: @escaping @MainActor () -> Date,
        sleep: @escaping @Sendable (TimeInterval) async throws -> Void = { try await Task.sleep(for: .seconds($0)) }
    ) {
        self.reportRepository = reportRepository
        self.countryRepository = countryRepository
        self.sentNotice = sentNotice
        self.now = now
        self.sleep = sleep
        updateCooldown()
    }

    /// 정리한 내용의 글자 수.
    var bodyLength: Int {
        ReportDraft.length(ofInput: content)
    }

    /// 남은 글자 수. 넘치면 음수다.
    var remainingLength: Int {
        ReportDraft.bodyLengthRange.upperBound - bodyLength
    }

    /// 무언가 쓰기 시작했지만 아직 최소 길이에 못 미친다.
    var isBodyTooShort: Bool {
        bodyLength > 0 && bodyLength < ReportDraft.bodyLengthRange.lowerBound
    }

    var isCoolingDown: Bool {
        cooldownEndsAt != nil
    }

    /// 보내기 버튼을 누를 수 있는지.
    var canSubmit: Bool {
        draft?.isValid == true && !isSending && !isCoolingDown
    }

    /// 뒤로 갈 때 확인할 입력이 있는지. 보낸 뒤에는 묻지 않는다. 보내는 중에는 화면이 뒤로 가기를 막는다.
    var hasUnsentInput: Bool {
        !didSend && (category != nil || iso2 != nil || bodyLength > 0)
    }

    private var draft: ReportDraft? {
        category.map { ReportDraft(category: $0, iso2: iso2, body: content) }
    }

    /// 나라 고르기에 쓸 나라 목록을 읽는다. 세계 탭을 연 적이 없으면 저장된 목록이 없어 서버에서 받는다.
    func load() async {
        updateCooldown()
        if let cached = await countryRepository.cachedCountries() {
            countries = cached
        } else {
            // 받지 못하면 비워 둔다. 화면이 내용에 나라 이름을 적어 달라고 안내한다.
            countries = await (try? countryRepository.refreshCountries()) ?? []
        }
    }

    /// 쿨다운이 끝날 때까지 기다린다. 화면이 `cooldownEndsAt` 이 바뀔 때마다 부르고, 화면을 떠나면 취소된다.
    ///
    /// 깰 때마다 주입한 시계로 다시 판정한다. 기다리는 동안 기기 시각이 바뀌어도 한 번에 `cooldown` 넘게 자지 않으므로
    /// 다시 판정할 기회가 온다.
    func waitForCooldown() async {
        while let end = cooldownEndsAt {
            let remaining = min(max(end.timeIntervalSince(now()), 0), Self.cooldown)
            do {
                try await sleep(remaining)
            } catch is CancellationError {
                // 화면을 떠났다. 다시 나타나면 새로 기다린다.
                return
            } catch {
                // 기다리기 자체가 실패했다. 지금 시각으로 한 번 판정하고 멈춘다(다시 나타나면 새로 기다린다).
                updateCooldown()
                return
            }
            updateCooldown()
        }
    }

    /// 쿨다운이 끝났는지 다시 본다.
    ///
    /// 기기 시각을 과거로 돌려 지금이 보낸 시각보다 이르면 쿨다운을 두지 않는다. 돌린 만큼 버튼이 꺼져 있게 되기
    /// 때문이다. 횟수는 서버의 하루 한도가 다시 막는다.
    func updateCooldown() {
        guard let sentAt = reportRepository.lastSentAt() else {
            cooldownEndsAt = nil
            return
        }
        let elapsed = now().timeIntervalSince(sentAt)
        cooldownEndsAt = (0 ..< Self.cooldown).contains(elapsed) ? sentAt.addingTimeInterval(Self.cooldown) : nil
    }

    func submit() async {
        guard canSubmit, let draft else {
            return
        }
        isSending = true
        failure = nil
        defer { isSending = false }
        let repository = reportRepository
        // 화면이 사라져 버튼 작업이 취소돼도 요청은 끝까지 보낸다. 바깥 취소가 전해지지 않는 별도 Task 다.
        // 끊으면 서버는 저장했는데 앱은 실패로 알고 전송 시각도 남기지 않아 같은 신고를 다시 보내게 된다.
        let result = await Task { () async -> Result<Void, ReportError> in
            do throws(ReportError) {
                try await repository.submit(draft)
                return .success(())
            } catch {
                return .failure(error)
            }
        }.value
        switch result {
        case .success:
            didSend = true
            sentNotice.post()
        case let .failure(error):
            failure = error
            failureCount += 1
        }
        updateCooldown()
    }
}
