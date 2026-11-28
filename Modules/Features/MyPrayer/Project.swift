//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "MyPrayer",
    interfaceDependencies: [
        .module(.navigation),
    ],
    dependencies: [
        .module(.countryProfile),
        .module(.designSystem),
        .module(.domain),
        .module(.navigation),
        // 기도한 나라에서 국가 상세(WorldRoute.country)로 이동한다.
        .module(.featureInterface("World")),
    ],
    // 정렬 테스트가 Domain 의 PrayedCountry 샘플을 쓴다.
    testDependencies: [
        .module(.domain),
    ],
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.domain),
        .module(.navigation),
    ]
)
