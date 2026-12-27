import AppKit
import SwiftUI

struct AppUpdateStatusView: View {
    let themeStore: ThemeStore

    var body: some View {
        HStack {
            Text(AppVersion.displayString)
                .foregroundStyle(themeStore.fontColor())
                .textSelection(.enabled)
            Link("View releases on GitHub", destination: URL(string: "https://github.com/Darkroom4364/look/releases")!)
        }
        .font(themeStore.uiFont(size: CGFloat(themeStore.settings.fontSize - 1), weight: .semibold))
    }
}
