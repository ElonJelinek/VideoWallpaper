#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=${VERSION:-0.0.2}
OUTPUT="$ROOT/dist/VideoWallpaper-$VERSION"
APP="$OUTPUT/VideoWallpaper.app"
SWIFTC=${SWIFTC:-/Library/Developer/CommandLineTools/usr/bin/swiftc}
SDK=${SDK:-/Library/Developer/CommandLineTools/SDKs/MacOSX13.1.sdk}
MODULE_CACHE="$ROOT/dist/SwiftModuleCache/VideoWallpaper001"

if [ -e "$OUTPUT" ]; then
    echo "Output already exists: $OUTPUT" >&2
    echo "Move it aside before rebuilding." >&2
    exit 1
fi
if [ ! -x "$SWIFTC" ]; then
    echo "Swift compiler not found: $SWIFTC" >&2
    exit 1
fi
if [ ! -d "$SDK" ]; then
    SDK=$(xcrun --show-sdk-path)
fi
if ! find "$ROOT/video" -maxdepth 1 -type f \
    \( -iname '*.mp4' -o -iname '*.mov' -o -iname '*.m4v' \) | grep -q .; then
    echo "No MP4, MOV or M4V video found in $ROOT/video" >&2
    exit 1
fi

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$MODULE_CACHE"

"$SWIFTC" -O -module-name VideoWallpaper \
    -module-cache-path "$MODULE_CACHE" \
    -target x86_64-apple-macosx10.15 -sdk "$SDK" \
    -o "$APP/Contents/MacOS/VideoWallpaper" \
    "$ROOT/VideoWallpaper/App/AppDelegate.swift" \
    "$ROOT/VideoWallpaper/App/Localization.swift" \
    "$ROOT/VideoWallpaper/App/StatusBarController.swift" \
    "$ROOT/VideoWallpaper/Rendering/CrossfadeVideoView.swift" \
    "$ROOT/VideoWallpaper/System/KeepAwakeController.swift" \
    "$ROOT/VideoWallpaper/Wallpaper/VideoPlaylistStore.swift" \
    "$ROOT/VideoWallpaper/Wallpaper/WallpaperWindowController.swift" \
    -framework AppKit -framework AVFoundation -framework QuartzCore

cp "$ROOT/VideoWallpaper/Info.plist" "$APP/Contents/Info.plist"
plutil -replace CFBundleExecutable -string "VideoWallpaper" "$APP/Contents/Info.plist"
# Preserve the existing identifier so saved playlists and preferences survive
# the visible application-name change.
plutil -replace CFBundleIdentifier -string "com.randwind.sharks3d.video" "$APP/Contents/Info.plist"
plutil -replace LSMinimumSystemVersion -string "10.15" "$APP/Contents/Info.plist"
cp "$ROOT/VideoWallpaper/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp "$ROOT/VideoWallpaper/MenuBarIcon.png" "$APP/Contents/Resources/MenuBarIcon.png"
cp -R "$ROOT/video" "$APP/Contents/Resources/video"
cp -R "$ROOT/VideoWallpaper/Resources/"*.lproj "$APP/Contents/Resources/"

codesign --force --deep --sign - "$APP"

echo "Standalone video wallpaper: $APP"
