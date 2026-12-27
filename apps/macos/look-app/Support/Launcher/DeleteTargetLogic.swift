import Foundation

enum DeleteTargetLogic {
    /// Keyboard deletion is disabled while another launcher surface owns the
    /// window, so a selection hidden behind an overlay cannot be mutated.
    /// Command mode is already excluded upstream by `KeyboardSelectionMonitor`,
    /// which never forwards Cmd+D while the command input has focus.
    static func allowsKeyboardDelete(
        showsThemeSettings: Bool,
        showsHelpScreen: Bool
    ) -> Bool {
        !showsThemeSettings && !showsHelpScreen
    }

    static func removesClipboardHistory(_ result: LauncherResult?) -> Bool {
        result?.kind == .clipboard
    }

    /// URL-scheme targets contain a ":" and don't start at the filesystem root.
    static func isURLScheme(_ path: String) -> Bool {
        path.contains(":") && !path.hasPrefix("/")
    }

}
