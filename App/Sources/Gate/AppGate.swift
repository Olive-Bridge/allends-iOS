//
//  AppGate.swift
//  AllEnds
//

import Domain

/// 앱을 덮는 화면. 한 번에 하나만 보이고, 반투명한 바탕 위 가운데 카드로 그린다(`AppGateView`).
///
/// 우선순위: 강제 업데이트 > 닫을 수 없는 공지 > 권장 업데이트 > 닫을 수 있는 공지.
enum AppGate: Hashable {
    case none
    /// 최소 버전보다 낮다. 닫을 수 없다.
    case requiredUpdate(UpdatePolicy)
    /// 닫을 수 없는 공지(점검 안내 등). 기간이 끝날 때까지 앱을 막는다.
    case blockingNotice(Notice)
    /// 최신 버전보다 낮다. 닫으면 그 최신 버전으로는 다시 띄우지 않는다.
    case recommendedUpdate(UpdatePolicy)
    /// 닫을 수 있는 공지. 닫으면 다음 공지를 본다.
    case notice(Notice)

    /// 앱을 쓰지 못하게 막는지. 막는 동안 딥링크는 미룬다.
    var blocksApp: Bool {
        switch self {
        case .requiredUpdate, .blockingNotice: true
        case .none, .recommendedUpdate, .notice: false
        }
    }

    /// 지금 보일 화면을 고른다.
    ///
    /// - Parameters:
    ///   - update: 서버 업데이트 정책. 없으면 업데이트를 요구하지 않는다.
    ///   - notices: 지금 보일 공지(`ConfigRepository.visibleNotices(in:now:)` 결과). 서버 순서대로 고른다.
    ///   - appVersion: 설치된 앱 버전. 해석하지 못했으면 `nil` 이고 업데이트를 요구하지 않는다.
    ///   - dismissedUpdateVersion: 사용자가 권장 업데이트를 닫았을 때의 최신 버전.
    static func resolve(
        update: UpdatePolicy?,
        notices: [Notice],
        appVersion: AppVersion?,
        dismissedUpdateVersion: AppVersion?
    ) -> AppGate {
        let requirement = appVersion.flatMap { version in update?.requirement(for: version) } ?? UpdateRequirement.none
        if let update, requirement == .required {
            return .requiredUpdate(update)
        }
        if let blocking = notices.first(where: { !$0.isDismissible }) {
            return .blockingNotice(blocking)
        }
        if let update, requirement == .recommended, Self.isNewer(update.latestVersion, than: dismissedUpdateVersion) {
            return .recommendedUpdate(update)
        }
        if let notice = notices.first(where: \.isDismissible) {
            return .notice(notice)
        }
        return .none
    }

    /// 닫은 적이 없거나, 닫았을 때보다 새 버전인지.
    private static func isNewer(_ latest: AppVersion, than dismissed: AppVersion?) -> Bool {
        dismissed.map { $0 < latest } ?? true
    }
}
