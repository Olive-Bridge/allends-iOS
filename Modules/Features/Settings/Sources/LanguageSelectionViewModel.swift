//
//  LanguageSelectionViewModel.swift
//  Settings
//

import Domain
import Observation

/// 앱 언어 선택. 고르면 앱 전체 설정에 바로 쓴다.
@MainActor
@Observable
public final class LanguageSelectionViewModel {
    @ObservationIgnored private let preferences: any AppPreferencesControlling

    public init(preferences: any AppPreferencesControlling) {
        self.preferences = preferences
    }

    var selection: AppLanguage {
        preferences.language
    }

    func select(_ language: AppLanguage) {
        preferences.setLanguage(language)
    }
}
