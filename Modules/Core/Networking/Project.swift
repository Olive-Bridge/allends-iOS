//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

/// OpenAPI 생성 클라이언트와 미들웨어(요청 ID·로그·재시도).
/// 명세는 `Scripts/openapi-sync.sh` 가 서버 코드에서 만들고, 생성물은 `Scripts/openapi-generate.sh` 로 만든다(README 참고).
///
/// NetworkingTesting 에는 요청 기록 대역(`RecordingNetworkActivityObserver`)을 둔다.
let project = Project.core(
    name: "Networking",
    dependencies: [
        .external(name: "OpenAPIRuntime"),
        .external(name: "OpenAPIURLSession"),
        .external(name: "HTTPTypes"),
    ],
    testDependencies: [
        .external(name: "OpenAPIRuntime"), // 미들웨어 테스트가 HTTPBody 를 만든다
        .external(name: "HTTPTypes"),
        .testing(.networking), // 테스트가 자기 픽스처·대역을 쓴다
    ],
    hasTestingSupport: true
)
