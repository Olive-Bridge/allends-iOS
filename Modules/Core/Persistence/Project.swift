//
//  Project.swift
//  AllEndsManifests
//

import ProjectDescription
import ProjectDescriptionHelpers

/// 기기 안 저장소. 키-값 설정(`KeyValueStore`, `UserDefaultsKeyValueStore`, `SettingKey`)과
/// 응답 스냅샷 파일(`SnapshotStore`, `FileSnapshotStore`)과 그 에러(`PersistenceError`).
/// Foundation 외에는 import 하지 않는다. Domain 을 모르므로 엔티티 변환은 Data 가 맡는다.
/// 비밀값(토큰 등)은 여기 두지 않는다.
///
/// PersistenceTesting 에는 메모리 대역(`InMemoryKeyValueStore`, `InMemorySnapshotStore`)과 실패 대역을 둔다.
/// Data 테스트가 재사용한다. `InMemoryKeyValueStore` 의 락 때문에 Testing 타깃은 `os` 도 import 한다.
let project = Project.core(
    name: "Persistence",
    testDependencies: [
        .testing(.core("Persistence")), // 테스트가 자기 픽스처·대역을 쓴다
    ],
    hasTestingSupport: true
)
