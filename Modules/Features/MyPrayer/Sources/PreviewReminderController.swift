//
//  PreviewReminderController.swift
//  MyPrayer
//

#if DEBUG
    import Domain

    /// 미리보기용 `ReminderControlling`. 기본 설정과 허용된 권한을 메모리에 둔다.
    @MainActor
    final class PreviewReminderController: ReminderControlling {
        private var stored = ReminderSettings.default

        func settings() -> ReminderSettings {
            stored
        }

        func authorization() async -> ReminderAuthorization {
            .authorized
        }

        func requestAuthorization() async -> ReminderAuthorization {
            .authorized
        }

        func updateSettings(_ settings: ReminderSettings) async {
            stored = settings
        }
    }
#endif
