import Combine
import Foundation

@_silgen_name("look_set_indexed_folders")
private func look_set_indexed_folders(_ json: UnsafePointer<CChar>)

/// Folder access is a capability, not a config value. Keep the exact URL that
/// acquired each scope so removal can release it after invalidating the index.
@MainActor
final class IndexedFolders: ObservableObject {
    static let shared = IndexedFolders()
    private static let bookmarksKey = "privacy.indexedFolderBookmarks"
    private struct Grant {
        let url: URL
        let bookmark: Data
    }

    @Published private(set) var paths: [String] = []
    @Published private(set) var warning: String?
    private var grants: [Grant] = []

    private init() {
        let bookmarks = UserDefaults.standard.array(forKey: Self.bookmarksKey) as? [Data] ?? []
        for bookmark in bookmarks {
            do {
                try acquire(bookmark)
            } catch {
                warning = "A folder is no longer available. Choose it again to resume indexing."
            }
        }
        if !bookmarks.isEmpty { publish() }
    }

    func add(_ selection: URL) {
        // The open panel hands out an implicit scope. Keep only our own
        // balanced, explicitly read-only bookmark scope after this returns.
        defer { selection.stopAccessingSecurityScopedResource() }
        do {
            let bookmark = try Self.bookmark(for: selection)
            try acquire(bookmark)
            warning = nil
            publish()
        } catch {
            warning = (error as? GrantError)?.message ?? "Could not retain read access. Choose a readable local folder."
        }
    }

    func remove(_ path: String) {
        guard let index = grants.firstIndex(where: { $0.url.path == path }) else { return }
        let grant = grants.remove(at: index)
        warning = nil
        publish()
        grant.url.stopAccessingSecurityScopedResource()
    }

    func disable() {
        let previous = grants
        grants.removeAll()
        warning = nil
        publish()
        for grant in previous { grant.url.stopAccessingSecurityScopedResource() }
    }

    private static func bookmark(for url: URL) throws -> Data {
        try url.bookmarkData(
            options: [.withSecurityScope, .securityScopeAllowOnlyReadAccess],
            includingResourceValuesForKeys: nil, relativeTo: nil)
    }

    private enum GrantError: Error {
        case unavailable, tooBroad, overlapping

        var message: String {
            switch self {
            case .unavailable: "Select a readable local folder, not a link."
            case .tooBroad: "Choose a specific folder, not a volume, home or system directory."
            case .overlapping: "Already covered by another selection. Remove overlapping folders first."
            }
        }
    }

    private func acquire(_ bookmark: Data) throws {
        var stale = false
        let url = try URL(
            resolvingBookmarkData: bookmark, options: [.withSecurityScope, .withoutUI, .withoutMounting],
            relativeTo: nil, bookmarkDataIsStale: &stale)
        guard url.startAccessingSecurityScopedResource() else { throw GrantError.unavailable }
        do {
            let values = try url.resourceValues(forKeys: [
                .isDirectoryKey, .isSymbolicLinkKey, .isVolumeKey, .volumeIsLocalKey,
            ])
            guard values.isDirectory == true, values.isSymbolicLink != true, values.volumeIsLocal == true else {
                throw GrantError.unavailable
            }
            let path = url.standardizedFileURL.path
            guard values.isVolume != true,
                !["/", "/Users", "/System", "/Library", "/private", "/Volumes", NSHomeDirectory()].contains(path),
                !(url.deletingLastPathComponent().path == "/Users")
            else { throw GrantError.tooBroad }
            guard
                !grants.contains(where: {
                    let other = $0.url.standardizedFileURL.path
                    return path == other || path.hasPrefix(other + "/") || other.hasPrefix(path + "/")
                })
            else { throw GrantError.overlapping }
            grants.append(Grant(url: url, bookmark: stale ? try Self.bookmark(for: url) : bookmark))
        } catch {
            url.stopAccessingSecurityScopedResource()
            throw error
        }
    }

    private func publish() {
        let roots = grants.map { $0.url.path }
        UserDefaults.standard.set(grants.map(\.bookmark), forKey: Self.bookmarksKey)
        // An array of Swift strings is always valid JSON. Fail closed if encoding fails.
        let json = (try? JSONEncoder().encode(roots)).map { String(decoding: $0, as: UTF8.self) } ?? "[]"
        json.withCString { look_set_indexed_folders($0) }
        paths = roots
    }
}
