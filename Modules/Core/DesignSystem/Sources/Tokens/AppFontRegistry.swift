//
//  AppFontRegistry.swift
//  DesignSystem
//

import CoreText
import Foundation
import os

/// 이 모듈 번들의 서체 파일을 프로세스에 등록한다.
///
/// `UIAppFonts` 는 앱의 메인 번들만 보므로, 모듈 리소스의 서체는 코드로 등록해야 한다.
/// 앱·데모·테스트 어디서든 `AppFontProvider` 를 처음 만들 때 한 번 등록된다.
enum AppFontRegistry {
    /// 등록은 프로세스에 한 번이면 된다. `static let` 초기화는 한 번만, 스레드 안전하게 실행된다.
    private static let registration: Void = {
        let urls = Bundle.module.urls(forResourcesWithExtension: FileExtension.openType, subdirectory: nil) ?? []
        guard !urls.isEmpty else {
            Logger(subsystem: LogName.subsystem, category: LogName.category)
                .error("DesignSystem 번들에 서체 파일이 없습니다. 제목이 시스템 서체로 보입니다.")
            return
        }
        // 실패(이미 등록됨 등)해도 Font.custom 이 시스템 서체로 대신 그리므로 화면은 깨지지 않는다.
        CTFontManagerRegisterFontURLs(urls as CFArray, .process, true, nil)
    }()

    static func registerIfNeeded() {
        registration
    }

    private enum FileExtension {
        static let openType = "otf"
    }

    private enum LogName {
        static let subsystem = "DesignSystem"
        static let category = "Fonts"
    }
}
