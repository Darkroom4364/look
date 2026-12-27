import Darwin
import Foundation

enum ConfigPathResolver {
    static let productionBundleIdentifier = "io.github.Darkroom4364.LookLocal"
    // Foundation resolves this to the sandbox container, unlike an inherited
    // shell HOME. Neither config nor executables can be redirected by the CLI.
    private static let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
    nonisolated static let extensionsKey = "privacy.allowLocalExtensions"
    nonisolated static let extensionsEnabled = UserDefaults.standard.bool(forKey: extensionsKey)
    static let dataDirectory = home.appendingPathComponent("Library/Application Support/LookLocal", isDirectory: true)
    private static let configDirectory = home.appendingPathComponent(".look-local", isDirectory: true)

    static func resolvedPath() -> String {
        return configDirectory.appendingPathComponent(AppVersion.isDevBuild ? "config.dev" : "config").path
    }

    /// Set every shared engine path before any settings or FFI singleton is initialized.
    /// In particular, never migrate upstream config or execute its source and connector scripts.
    static func configureEngine() {
        let config = resolvedPath()
        for directory in [dataDirectory, URL(fileURLWithPath: config).deletingLastPathComponent()] {
            do {
                try FileManager.default.createDirectory(
                    at: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            } catch {
                fatalError("Cannot create Look Local profile: \(error.localizedDescription)")
            }
        }
        let paths = [
            "HOME": home.path,
            "LOOK_DISABLE_EXTENSIONS": extensionsEnabled ? "0" : "1",
            "LOOK_CONFIG_PATH": config,
            "LOOK_DB_PATH": dataDirectory.appendingPathComponent("look.db").path,
            "LOOK_SOURCES_DIR": configDirectory.appendingPathComponent("sources").path,
            "LOOK_CONNECTORS_DIR": configDirectory.appendingPathComponent("connectors").path,
            "LOOK_LAUNCHPAD_FILE": configDirectory.appendingPathComponent("super-actions.toml").path,
            "LOOK_ROWS_CACHE_DIR": configDirectory.appendingPathComponent("cache/rows").path,
            "LOOK_TILES_CACHE_DIR": configDirectory.appendingPathComponent("cache/tiles").path,
        ]
        for (key, path) in paths {
            guard setenv(key, path, 1) == 0 else { fatalError("Cannot isolate \(key)") }
        }
    }
}
