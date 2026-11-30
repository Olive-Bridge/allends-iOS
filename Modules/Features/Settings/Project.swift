//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "Settings",
    interfaceDependencies: [
        .module(.navigation),
    ],
    dependencies: [
        // Joshua Project 주소를 오늘의 나라 화면과 함께 쓴다.
        .module(.countryProfile),
        .module(.designSystem),
        .module(.domain),
        .module(.navigation),
    ],
    testDependencies: [
        .module(.domain),
        .testing(.domain), // 설정 저장소·앱 설정 대역
    ],
    testsImportInterface: false,
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.domain),
        .testing(.domain), // 서버·앱 설정 대신 쓰는 대역
        .module(.navigation),
    ]
)
