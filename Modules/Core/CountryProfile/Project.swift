//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

/// 오늘의 나라와 국가 상세가 함께 쓰는 화면 조각. 피처끼리는 의존할 수 없어 Core 에 둔다.
///
/// 화면만 다루는 모듈이므로 DesignSystem 처럼 기본 격리를 MainActor 로 둔다.
let project = Project.core(
    name: "CountryProfile",
    dependencies: [
        .module(.designSystem),
        .module(.domain),
    ],
    // 표시 함수 테스트가 Domain 의 LocalDate·ImageScale 을 쓴다.
    testDependencies: [
        .module(.domain),
    ],
    hasResources: true,
    isMainActorByDefault: true
)
