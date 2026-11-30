//
//  StubAppPreferences.swift
//  DomainTesting
//

import Domain
import Observation

/// 메모리에 값을 두는 `AppPreferencesControlling`. 바꾼 값을 그대로 돌려준다.
@MainActor
@Observable
public final class StubAppPreferences: AppPreferencesControlling {
    public private(set) var appearance: AppearanceMode
    public private(set) var textSize: AppTextSize
    public private(set) var language: AppLanguage

    public init(
        appearance: AppearanceMode = .system,
        textSize: AppTextSize = .system,
        language: AppLanguage = .fallback
    ) {
        self.appearance = appearance
        self.textSize = textSize
        self.language = language
    }

    public func setAppearance(_ appearance: AppearanceMode) {
        self.appearance = appearance
    }

    public func setTextSize(_ textSize: AppTextSize) {
        self.textSize = textSize
    }

    public func setLanguage(_ language: AppLanguage) {
        self.language = language
    }
}
