//
//  DailyContentPreparer.swift
//  Data
//

import Diagnostics
import Domain
import Persistence

/// 오늘·내일의 나라 코드와 그 나라 상세를 받아 저장하고, 오래된 저장본을 지우는 `DailyContentPreparing` 구현.
///
/// 순서: 정리 → 오늘 코드 → 내일 코드 → 받은 나라마다 상세. 정리를 먼저 해서, 네트워크를 기다리는 동안(또는 그 사이 앱이
/// 정지돼도) 화면이 어제보다 오래된 Joshua Project 수치를 읽지 않게 한다. 각 단계의 실패는 다음 단계를 막지 않는다.
/// 실패는 Repository 가 이미 보고했으므로 여기서는 다시 보고하지 않는다.
///
/// 겹쳐 불리면 진행 중인 준비에 합류한다(언어가 달라도 합류한다. 언어를 바꾼 직후라면 다음 활성화 때 다시 받는다).
public actor DailyContentPreparer: DailyContentPreparing {
    private let todayRepository: any TodayRepository
    private let countryRepository: any CountryRepository
    private let dateProvider: any CurrentDateProviding
    private let cleaner: SnapshotCleaner
    private var running: Task<Void, Never>?
    /// 진행 중인 준비에 합류할 때 부른다. 테스트가 합류 시점을 알기 위한 것으로, 앱은 넘기지 않는다.
    private let onJoin: (@Sendable () -> Void)?

    public init(
        todayRepository: any TodayRepository,
        countryRepository: any CountryRepository,
        store: any SnapshotStore,
        dateProvider: any CurrentDateProviding,
        reporter: any DiagnosticReporting
    ) {
        self.init(
            todayRepository: todayRepository,
            countryRepository: countryRepository,
            store: store,
            dateProvider: dateProvider,
            reporter: reporter,
            onJoin: nil
        )
    }

    init(
        todayRepository: any TodayRepository,
        countryRepository: any CountryRepository,
        store: any SnapshotStore,
        dateProvider: any CurrentDateProviding,
        reporter: any DiagnosticReporting,
        onJoin: (@Sendable () -> Void)?
    ) {
        self.todayRepository = todayRepository
        self.countryRepository = countryRepository
        self.dateProvider = dateProvider
        cleaner = SnapshotCleaner(store: store, reporter: reporter)
        self.onJoin = onJoin
    }

    public func prepare(language: AppLanguage) async {
        if let running {
            onJoin?()
            await running.value
            return
        }
        let task = Task { await self.run(language: language) }
        running = task
        await task.value
        running = nil
    }

    private func run(language: AppLanguage) async {
        let today = dateProvider.today()
        await cleaner.clean(today: today)
        var codes: [String] = []
        // 서버는 UTC 오늘 ±1일만 받는다. 동쪽 시간대(한국은 오전 9시 전)의 현지 "내일"은 범위 밖이라 보내지 않는다.
        let latest = dateProvider.utcToday().adding(days: 1)
        for date in [today, today.adding(days: 1)] where date <= latest {
            do {
                let country = try await todayRepository.refreshCountry(on: date)
                if !codes.contains(country.iso2) {
                    codes.append(country.iso2)
                }
            } catch .dateOutOfRange {
                // 기기 시계가 틀리면 위에서 거르지 못한 날짜가 범위 밖일 수 있다. 정상 흐름으로 건너뛴다.
                continue
            } catch {
                // Repository 가 이미 보고했다. 남은 단계(다른 날, 상세, 정리)는 계속한다.
                continue
            }
        }
        for iso2 in codes {
            do {
                _ = try await countryRepository.refreshDetail(iso2: iso2, language: language)
            } catch {
                // Repository 가 이미 보고했다. 다른 나라와 정리는 계속한다.
                continue
            }
        }
    }
}
