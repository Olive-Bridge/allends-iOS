//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "Today",
    interfaceDependencies: [
        .module(.navigation),
    ],
    dependencies: [
        .module(.countryProfile),
        .module(.designSystem),
        .module(.domain),
        .module(.navigation),
    ],
    // 오늘 탭은 자기 Route 로 이동하지 않는다. TodayRoute 는 App 이 탭을 만들 때만 쓴다.
    implementationImportsInterface: false,
    testDependencies: [
        .module(.domain),
        .testing(.domain), // Repository·날짜·설정 대역
    ],
    testsImportInterface: false,
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.domain),
        .testing(.domain), // 서버 대신 샘플을 돌려주는 대역
        .module(.navigation),
    ]
)
