#!/bin/bash
set -euo pipefail

app=${1:?usage: verify-offline.sh LookLocal.app}
codesign --verify --strict --deep "$app"
# Inspect the signed executable, not just the source plist: Xcode and later
# signing steps can both change its sandbox permissions.
codesign -d --entitlements - --xml "$app" | /usr/bin/python3 -c '
import plistlib, sys
entitlements = plistlib.loads(sys.stdin.buffer.read())
if entitlements.get("com.apple.security.app-sandbox") is not True:
    sys.exit("Offline build requires App Sandbox")
for key in entitlements:
    if key.startswith(("com.apple.security.network.", "com.apple.security.temporary-exception.network.")):
        sys.exit("Offline build contains network entitlement: " + key)
print("Verified sandboxed offline signature")'
