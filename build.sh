#!/bin/bash
# Builds eero-mac and assembles a proper, launchable .app bundle.
#
# A bare binary dropped into Contents/MacOS/ isn't a real app bundle as far as
# macOS is concerned: without a CFBundleIdentifier (from Info.plist) bound
# into the code signature, system services that need to register the process
# -- like UNUserNotificationCenter -- fail and the app aborts. This script
# does the packaging steps that were missing.
#
# The build itself is done in a scratch directory outside the project folder.
# If the project lives under iCloud Drive (e.g. ~/Documents, ~/Desktop),
# newly-written build products get `com.apple.FinderInfo` / file-provider
# extended attributes stamped on them by the sync daemon, and recent
# Xcode/swift build toolchains refuse to codesign files carrying those
# ("resource fork, Finder information, or similar detritus not allowed").
# Building elsewhere sidesteps that.
set -euo pipefail

cd "$(dirname "$0")"

CONFIG="${1:-debug}"           # debug | release
APP="eero.app"
BIN_NAME="eero-mac"            # product name from Package.swift
EXE_NAME="eero"                # CFBundleExecutable in Packaging/Info.plist
SCRATCH="${TMPDIR:-/tmp}/eero-mac-build"

echo "==> swift build -c $CONFIG (scratch: $SCRATCH)"
swift build -c "$CONFIG" --scratch-path "$SCRATCH"

BIN_PATH="$SCRATCH/$CONFIG/$BIN_NAME"
if [ ! -f "$BIN_PATH" ]; then
    echo "error: built binary not found at $BIN_PATH" >&2
    exit 1
fi

# Assemble and sign in the scratch dir, not the project dir: if the project
# lives under an iCloud-synced folder, the sync daemon races to re-stamp
# extended attributes on files the moment they're written, and codesign
# rejects a bundle mid-restamp. Signing outside the synced folder avoids the
# race; the bundle is already validly signed by the time it's moved in.
STAGED="$SCRATCH/$APP"
echo "==> assembling $APP (staged at $STAGED)"
rm -rf "$STAGED"
mkdir -p "$STAGED/Contents/MacOS"
mkdir -p "$STAGED/Contents/Resources"
cp "$BIN_PATH" "$STAGED/Contents/MacOS/$EXE_NAME"
cp Packaging/Info.plist "$STAGED/Contents/Info.plist"

echo "==> codesigning (ad-hoc)"
codesign --force --deep --sign - "$STAGED"

rm -rf "$APP"
mv "$STAGED" "$APP"

echo "==> done: $APP"
codesign -dvvv "$APP" 2>&1 | grep -E "Identifier|Info.plist|TeamIdentifier"
