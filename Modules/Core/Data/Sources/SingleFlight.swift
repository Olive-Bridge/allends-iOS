//
//  SingleFlight.swift
//  Data
//

/// 같은 키의 요청이 진행 중이면 새로 보내지 않고 그 결과를 함께 기다리게 한다.
///
/// 앱이 활성화되면 하루치 준비(`DailyContentPreparer`)와 오늘 탭이 같은 오늘의 나라·상세를 거의 동시에 부른다.
/// 서버에는 한 번만 보낸다. 끝난 요청은 기억하지 않는다(결과 캐시는 저장본이 맡는다).
///
/// 요청은 부른 쪽 작업과 떨어진 작업에서 돈다. 먼저 부른 화면이 사라져 취소돼도 함께 기다리는 쪽의 요청은 끊기지 않고,
/// 받은 결과는 저장본에 남는다.
actor SingleFlight<Key: Hashable & Sendable, Value: Sendable, Failure: Error> {
    private var running: [Key: Task<Result<Value, Failure>, Never>] = [:]
    /// 진행 중인 요청에 합류할 때 부른다. 테스트가 합류 시점을 알기 위한 것으로, 앱은 넘기지 않는다.
    private let onJoin: (@Sendable () -> Void)?

    init(onJoin: (@Sendable () -> Void)? = nil) {
        self.onJoin = onJoin
    }

    func run(
        _ key: Key,
        operation: @escaping @Sendable () async throws(Failure) -> Value
    ) async throws(Failure) -> Value {
        if let task = running[key] {
            onJoin?()
            return try await task.value.get()
        }
        let task = Task<Result<Value, Failure>, Never> {
            do throws(Failure) {
                return try await .success(operation())
            } catch {
                return .failure(error)
            }
        }
        running[key] = task
        let result = await task.value
        running[key] = nil
        return try result.get()
    }
}
