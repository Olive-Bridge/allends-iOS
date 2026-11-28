//
//  NetworkDefaults.swift
//  Networking
//

import Foundation
import HTTPTypes

/// 네트워크 계층의 기본값. 값을 바꿀 때는 여기만 고친다.
enum NetworkDefaults {
    /// 데이터가 오가지 않은 채 기다리는 최대 시간(전체 시간이 아니다). 응답 없이 멈춘 서버를 잡는다.
    static let requestTimeout: TimeInterval = 15
    /// 요청 하나의 전체 시간 상한. 기본값(7일)을 화면에서 기다릴 만한 시간으로 줄인다.
    static let resourceTimeout: TimeInterval = 30
    /// 오프라인이면 기다리지 않고 바로 실패한다. 화면에 "다시 시도"가 있으므로 사용자가 다시 부른다.
    /// 백그라운드·비긴급 작업이 생기면 그 작업용 세션에서만 켠다.
    static let waitsForConnectivity = false
    /// API 세션 URLCache 의 메모리 용량. 응답이 작아(나라 상세 수 KB) 몇 MB 면 충분하다.
    static let urlCacheMemoryCapacity = 4_194_304 // 4 MiB
    /// API 세션 URLCache 의 디스크 용량. Joshua Project 수치가 담긴 응답을 디스크에 남기지 않기 위해 0 이다
    /// (약관: 기기에 며칠 치만). 오프라인 대비는 Data 가 직접 저장하는 스냅샷이 맡고, 스냅샷은 오래된 것을 지운다.
    static let urlCacheDiskCapacity = 0
    static let maxRetries = 2
    static let retryBaseDelay: Duration = .milliseconds(500)
    /// 요청 로그의 category.
    static let logCategory = "Networking"
    /// 클라이언트 로그와 서버 로그를 잇는 헤더. 서버와 이름이 다르게 정해지면 여기만 바꾼다.
    static let requestIDField: HTTPField.Name = {
        guard let name = HTTPField.Name("X-Request-ID") else {
            preconditionFailure("X-Request-ID 는 올바른 헤더 이름이다")
        }
        return name
    }()

    static func makeSessionConfiguration() -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = requestTimeout
        configuration.timeoutIntervalForResource = resourceTimeout
        configuration.waitsForConnectivity = waitsForConnectivity
        // 정책은 기본값(.useProtocolCachePolicy) 그대로 둔다. 서버의 Cache-Control 을 따르고 만료되면 다시 받는다.
        configuration.urlCache = URLCache(memoryCapacity: urlCacheMemoryCapacity, diskCapacity: urlCacheDiskCapacity)
        return configuration
    }
}
