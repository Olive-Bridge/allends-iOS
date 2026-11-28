//
//  Project.swift
//  AllEndsManifests
//
//  Created by 김영훈 on 9/15/26.
//

import ProjectDescription
import ProjectDescriptionHelpers

/// Domain 은 아무것도 모른다. Foundation 외에는 import 하지 않는다.
/// SwiftUI 나 네트워킹 라이브러리가 여기 들어오면 레이어가 무너진 것이다.
///
/// 스텁·픽스처가 필요해지면 `hasTestingSupport: true` 로 DomainTesting 을 켜고 `Testing/Sources/` 에 둔다.
let project = Project.core(
    name: "Domain"
)
