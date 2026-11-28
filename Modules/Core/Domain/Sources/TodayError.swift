//
//  TodayError.swift
//  Domain
//

/// 오늘의 나라를 받지 못한 이유. 화면이 구분해야 하는 것만 case 로 둔다.
public enum TodayError: Error, Equatable, Sendable {
    /// 네트워크 실패, 서버 5xx. 다시 시도하면 될 수 있다.
    case unavailable
    /// 응답을 해석할 수 없거나 예상 밖의 거절.
    case invalidData
    /// 날짜가 서버 허용 범위(UTC 오늘 ±1일) 밖이다. 기기 날짜가 크게 어긋났거나 UTC+14 같은 지역의 내일이다.
    case dateOutOfRange
    /// 나라 순환이 아직 시작되지 않았다(출시 전).
    case rotationNotStarted
}
