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
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.domain),
        .module(.navigation),
    ]
)
