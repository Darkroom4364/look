# Look Local

A macOS fork of [Look](https://github.com/kunkka19xx/look) for fast local search. Open apps, find files, calculate and run commands without enabling online answers or activity recording. This is an independent project, not an upstream release.

## Build on macOS

Requires macOS 15+, full Xcode and Rust (stable and nightly via rustup).

```sh
git clone https://github.com/Darkroom4364/look.git
cd look
make app-build
open .build/xcode/Build/Products/Debug/LookLocal.app
```

Use Command-Space to toggle the launcher. If Spotlight owns that shortcut, set `launcher_hotkey` in the container's `.look-local/config` (see below). Command-comma opens Settings. For an optimized build, run `make app-build XCODE_CONFIG=Release` and use the `Release` directory instead. Keep signing enabled: App Sandbox depends on the app signature.

Build from source. The upstream Homebrew cask and Nix package install **Look**, not Look Local. Windows and Linux retain upstream behavior; the privacy controls below are macOS only.

## Privacy controls

**File indexing is off until you choose a folder.** In Settings → Advanced → File indexing, choose a local folder to grant read-only access. Only selected folders are indexed. Names, paths and modification times stay in memory; previews can read contents. Look Local remembers access with app-scoped bookmarks. Remove an individual folder or choose **Turn Off & Forget Folders** to stop watching and discard the file index. Neither legacy scan-root settings nor imported themes authorize scans. Installed app and System Settings discovery still run without a folder grant.

- **AI & web answers** starts off. Turning it on in Settings → Advanced and saving (`online_answers_enabled=true`) allows partial searches to go to DuckDuckGo and other online answer services, even with a local model. Online translation also requires this setting. A copied `ai_enabled=true` does not grant permission.
- **Clipboard history** starts off, with no polling. Choose text in memory for this session’s clips, or explicitly enable persistent text and images. Persistent history is not encrypted by the app. Switching away from persistent history clears its entries, not backups. Avoid copying secrets while recording.
- **Activity** starts off. Opt in to record launches and opened URLs for ranking. Turning it back off stops new writes, not existing records. Searches clear on reopening by default.
- **Weather** requires separate permission for IP geolocation and forecasts. There is no automatic update check or in-app extension marketplace. Login startup is off by default.
- **Local scripts, shell commands and connectors** are off by default. Change this in Settings → Extend, then quit and reopen. Only trust extensions that may read selected folders and local app data and use the network.
- **App Sandbox and Hardened Runtime** are enabled. There is no Finder automation or file deletion. Use Finder to manage files. System controls that depend on Apple Events may be unavailable. macOS still controls access to Contacts and Calendars. The app permits outgoing connections for opt-in services, explicit speed tests and similar actions; it is not a network firewall.

The sandbox home is `~/Library/Containers/io.github.Darkroom4364.LookLocal/Data/`. Inside it, `.look-local/` holds configuration, sources and connectors, and `Library/Application Support/LookLocal/` holds app data. AI conversations and remembered facts can be stored locally when using AI. The sandbox does not import or delete older profiles outside the container. If upgrading, review `~/.look-local/` and `~/Library/Application Support/LookLocal/` separately; an earlier build may have stored file paths there.

## Development

The native SwiftUI shell uses the shared Rust engine. Local search has a separate debounce from online suggestions. The matcher rejects impossible subsequences before scoring and preserves the original ranking algorithm for matches.

```sh
cargo test --manifest-path core/Cargo.toml -p look-matching -p look-engine --lib
swift test --package-path apps/macos
```

[Architecture](docs/architecture.md) and [development notes](DEVELOPMENT.md) describe the upstream architecture. Use the fork-specific paths and privacy settings above.

## License

Copyright (C) 2026 kunkka19xx

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version. See [LICENSE](LICENSE) for the full text.

## Contributors

Thanks to everyone who has contributed - see the [contributor graph](https://github.com/kunkka19xx/look/graphs/contributors).
