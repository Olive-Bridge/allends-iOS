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
    ],
    testDependencies: [
        .module(.domain),
        .module(.networking), // 생성 타입(Components.Schemas)
    ]
)
