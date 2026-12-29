import CoreServices
import Foundation

extension LauncherView {
    func extractTranslationQuery(from input: String) -> TranslationCommand? {
        let prefix = AppConstants.Launcher.QueryPrefix.translateWord
        if input.prefix(prefix.count).lowercased() == prefix {
            let text = input.dropFirst(prefix.count).trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : .lookup(text)
        }
        // Consume old translation shortcuts locally rather than passing them to browser search.
        if input.hasPrefix(AppConstants.Launcher.QueryPrefix.translate) || input.prefix(3).lowercased() == "tr " {
            return .network
        }
        return nil
    }

    func handleTranslation(command: TranslationCommand) {
        lookupPreviewTask?.cancel()
        switch command {
        case .network:
            showBanner("Web translation is unavailable offline.", style: .info, duration: 3.2)
        case .lookup(let text):
            lookupDefinition = Self.localDefinition(for: text)
        }
    }

    func previewLookupDefinition(for input: String) {
        lookupPreviewTask?.cancel()
        lookupDefinition = nil
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard case .lookup(let text) = extractTranslationQuery(from: trimmed) else { return }
        lookupPreviewTask = Task {
            try? await Task.sleep(for: .milliseconds(200))
            guard !Task.isCancelled, query.trimmingCharacters(in: .whitespacesAndNewlines) == trimmed else { return }
            lookupDefinition = Self.localDefinition(for: text)
        }
    }

    static func localDefinition(for text: String) -> LookupDefinition {
        let range = CFRange(location: 0, length: text.utf16.count)
        let raw = DCSCopyTextDefinition(nil, text as CFString, range)?.takeRetainedValue() as String?
        return LookupDefinition(query: text, presentation: raw.flatMap(DictionaryParser.parse))
    }
}
