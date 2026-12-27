import Foundation

/// Thin shell over the Rust-core long-term memory (core/ai/memory), which owns
/// the cap, dedup, and the `remember`/`forget` grammar. The shell supplies the
/// platform path.
@MainActor
enum MemoryStore {
    /// The store path, also handed to the Rust-core router (whose memory tier
    /// executes commands against this file).
    static var filePath: String? {
        ConfigPathResolver.dataDirectory
            .appendingPathComponent("ai-memory.json")
            .path
    }

    /// The stored facts as a model context block, empty when there are none.
    static func context() -> String {
        guard let path = filePath else { return "" }
        return EngineBridge.shared.aiMemoryContext(path: path)
    }
}
