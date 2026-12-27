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

Use Command-Space to toggle the launcher. If Spotlight owns that shortcut, set `launcher_hotkey` in `~/.look-local/config`. Command-comma opens Settings. For an optimized build, run `make app-build XCODE_CONFIG=Release` and use the `Release` directory instead.

Build from source. The upstream Homebrew cask and Nix package install **Look**, not Look Local. Windows and Linux retain upstream behavior; the privacy controls below are macOS only.

## Privacy controls

- **AI & web answers** starts off. Turning it on in Settings → Advanced and saving (`online_answers_enabled=true`) allows partial searches to go to DuckDuckGo and other online answer services, even with a local model. Online translation also requires this setting. A copied `ai_enabled=true` does not grant permission.
- **Clipboard history** starts off, with no polling. Choose text in memory for this session’s clips, or explicitly enable persistent text and images. Persistent history is not encrypted by the app. Switching away from persistent history clears its entries, not backups. Avoid copying secrets while recording.
- **Activity** starts off. Opt in to record launches and opened URLs for ranking. Turning it back off stops new writes, not existing records. Searches clear on reopening by default.
- **Weather** requires separate permission for IP geolocation and forecasts. There is no automatic update check or in-app extension marketplace. Login startup is off by default.
- Explicit actions such as opening a URL, web search (Command-Return) and speed tests can still use the network. This is not a firewall or a sandbox. Local scripts and connectors can run commands as you.

The fork uses `~/.look-local/` for configuration, sources and connectors, and `~/Library/Application Support/LookLocal/` for data. It does not migrate upstream settings or history. File search still indexes names and paths on disk; review scan roots and exclusions in Advanced. AI conversations and remembered facts can be stored locally when you use AI.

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
