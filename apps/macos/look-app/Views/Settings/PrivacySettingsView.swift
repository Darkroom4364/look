import SwiftUI

enum ClipboardMode: String {
    case off, session, persistent
}

/// Separate from theme presets and imported config files: replacing a theme must
/// never grant access to the pasteboard or start retaining activity.
enum PrivacyKey {
    static let clipboard = "privacy.clipboardMode"
    static let activity = "privacy.rememberActivity"
    static let weather = "privacy.weather"
}

struct PrivacySettingsView: View {
    @EnvironmentObject private var themeStore: ThemeStore
    @AppStorage(PrivacyKey.clipboard) private var clipboard: ClipboardMode = .off
    @AppStorage(PrivacyKey.activity) private var activity = false
    @AppStorage(PrivacyKey.weather) private var weather = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Clipboard history", selection: $clipboard) {
                Text("Off").tag(ClipboardMode.off)
                Text("Text in memory").tag(ClipboardMode.session)
                Text("Text & images on disk").tag(ClipboardMode.persistent)
            }
            .pickerStyle(.segmented)
            Text("On-disk history is not encrypted. Leaving that mode clears its saved clips.")
                .foregroundStyle(themeStore.mutedTextColor())
            Toggle("Remember launches and opened URLs on disk for ranking", isOn: $activity)
            Toggle("Allow the weather tile to use IP location and Open-Meteo", isOn: $weather)
            Text("Changes apply immediately. Turning off ranking stops recording but keeps past activity.")
                .foregroundStyle(themeStore.mutedTextColor())
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(themeStore.uiFont(size: CGFloat(themeStore.settings.fontSize - 2), weight: .regular))
        .foregroundStyle(themeStore.fontColor())
        .toggleStyle(.switch)
    }
}
