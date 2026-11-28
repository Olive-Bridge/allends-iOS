//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

/// Domain 은 아무것도 모른다. Foundation 외에는 import 하지 않는다.
/// SwiftUI 나 네트워킹 라이브러리가 여기 들어오면 레이어가 무너진 것이다.
///
/// DomainTesting 에는 Repository·날짜 스텁을 둔다. Data·피처·App 테스트가 `.testing(.domain)` 으로 가져간다.
/// `StubAppLanguageRepository` 의 락 때문에 Testing 타깃은 `os` 도 import 한다.
let project = Project.core(
    name: "Domain",
    hasTestingSupport: true
)
