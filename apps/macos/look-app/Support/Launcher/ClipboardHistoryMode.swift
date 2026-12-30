/// `clipboard_history_enabled` is the master switch. Only an explicit
/// opt-out should remove an existing user's saved history.
enum ClipboardHistoryMode {
    case off
    case session
    case persistent

    init(from values: [String: String]) {
        typealias Clipboard = AppConstants.Launcher.Clipboard
        if values[Clipboard.historyEnabledConfigKey].flatMap(ConfigFileLines.parseBool) == false {
            self = .off
        } else if values[Clipboard.historyPersistentConfigKey].flatMap(ConfigFileLines.parseBool) == false {
            self = .session
        } else {
            self = .persistent
        }
    }
}
