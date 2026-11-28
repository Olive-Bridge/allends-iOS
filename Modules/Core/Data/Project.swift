//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

/// Domain 의 Repository 프로토콜을 구현한다.
/// Feature 는 이 모듈을 모른다. 연결은 App 이 한다.
let project = Project.core(
    name: "Data",
    dependencies: [
        .module(.domain),
        .module(.diagnostics),
        .module(.networking),
        .module(.core("Persistence")),
    ],
    testDependencies: [
        .module(.domain),
        .testing(.domain), // 날짜·Repository 스텁
        .module(.diagnostics),
        .testing(.diagnostics), // SpyDiagnosticReporter
        .module(.networking), // 생성 타입(Components.Schemas)
        .module(.core("Persistence")),
        .testing(.core("Persistence")), // 메모리·실패 저장소 대역
        .external(name: "OpenAPIRuntime"), // 테스트가 런타임의 ClientError 를 만든다
    ]
)
