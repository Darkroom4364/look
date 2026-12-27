#!/usr/bin/env bash
set -euo pipefail

REPO="${LOOK_REPO:-Darkroom4364/look}"
VERSION="${LOOK_VERSION:-}"
DOWNLOAD_URL="${LOOK_DOWNLOAD_URL:-}"
APP_NAME="LookLocal.app"

resolve_latest_version() {
  local api_url
  api_url="https://api.github.com/repos/${REPO}/releases/latest"

  curl -fsSL "$api_url" | /usr/bin/python3 -c 'import json,sys; data=json.load(sys.stdin); tag=data.get("tag_name", ""); print(tag[1:] if tag.startswith("v") else tag)'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      REPO="$2"
      shift 2
      ;;
    --version)
      VERSION="$2"
      shift 2
      ;;
    --url)
      DOWNLOAD_URL="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This installer supports macOS only." >&2
  exit 1
fi

if [[ -z "$DOWNLOAD_URL" ]]; then
  if [[ -z "$VERSION" ]]; then
    VERSION="$(resolve_latest_version || true)"
    if [[ -z "$VERSION" ]]; then
      echo "Unable to resolve latest version from GitHub. Set LOOK_VERSION or pass --version <x.y.z>." >&2
      exit 1
    fi
    echo "Using latest release version: $VERSION"
  fi
  # Releases ship one asset per architecture; arm64 keeps the historical name.
  case "$(uname -m)" in
    arm64) ASSET="Look-${VERSION}-macOS.zip" ;;
    x86_64) ASSET="Look-${VERSION}-macOS-x86_64.zip" ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
  esac
  DOWNLOAD_URL="https://github.com/${REPO}/releases/download/v${VERSION}/${ASSET}"
fi

TMP_DIR="$(mktemp -d)"
ZIP_PATH="$TMP_DIR/look.zip"
EXTRACT_DIR="$TMP_DIR/extracted"

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "Downloading: $DOWNLOAD_URL"
curl -qfL --proto '=https' "$DOWNLOAD_URL" -o "$ZIP_PATH"

mkdir -p "$EXTRACT_DIR"
ditto -x -k "$ZIP_PATH" "$EXTRACT_DIR"

if [[ ! -d "$EXTRACT_DIR/$APP_NAME" ]]; then
  echo "Downloaded archive does not contain $APP_NAME" >&2
  exit 1
fi

# Verify the downloaded app before touching any existing installation.
codesign --verify --deep --strict -R='identifier "io.github.Darkroom4364.LookLocal"' "$EXTRACT_DIR/$APP_NAME"
spctl --assess --type execute "$EXTRACT_DIR/$APP_NAME"

TARGET_DIR="/Applications"
if [[ ! -w "$TARGET_DIR" ]]; then
  TARGET_DIR="$HOME/Applications"
  mkdir -p "$TARGET_DIR"
fi

TARGET_APP="$TARGET_DIR/$APP_NAME"
if [[ -d "$TARGET_APP" ]]; then
  rm -rf "$TARGET_APP"
fi

echo "Installing to: $TARGET_DIR"
ditto "$EXTRACT_DIR/$APP_NAME" "$TARGET_APP"

APP_EXECUTABLE="$TARGET_APP/Contents/MacOS/LookLocal"

echo "Installed $APP_NAME"

CLI_DIR=""
for candidate in "/opt/homebrew/bin" "/usr/local/bin" "$HOME/.local/bin"; do
  if [[ -d "$candidate" && -w "$candidate" ]]; then
    CLI_DIR="$candidate"
    break
  fi
done

if [[ -z "$CLI_DIR" ]]; then
  mkdir -p "$HOME/.local/bin"
  CLI_DIR="$HOME/.local/bin"
fi

CLI_PATH="$CLI_DIR/looklocal"
ln -sf "$APP_EXECUTABLE" "$CLI_PATH"

echo "CLI command installed: $CLI_PATH"
echo "Verify command path: which looklocal"
if [[ ":$PATH:" != *":$CLI_DIR:"* ]]; then
  echo "Add to PATH if needed: export PATH=\"$CLI_DIR:\$PATH\""
fi

echo "Launch it from Finder or run: open \"$TARGET_APP\""
