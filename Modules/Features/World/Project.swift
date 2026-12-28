//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "World",
    interfaceDependencies: [
        .module(.navigation),
    ],
    dependencies: [
        .module(.countryProfile),
        .module(.designSystem),
        .module(.domain),
        .module(.navigation),
    ],
    testDependencies: [
        .module(.countryProfile), // 병음 색인 테스트가 CountryNameCollation 을 쓴다.
        .module(.domain),
        .testing(.domain), // Repository·설정 대역
    ],
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.domain),
        .testing(.domain), // 서버 대신 샘플을 돌려주는 대역
        .module(.navigation),
    ]
)
