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
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.navigation),
    ]
)
