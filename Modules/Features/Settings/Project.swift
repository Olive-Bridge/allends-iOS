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
        .module(.designSystem),
        .module(.navigation),
    ],
    hasResources: true,
    hasDemoApp: true,
    demoDependencies: [
        .module(.designSystem),
        .module(.navigation),
    ]
)
