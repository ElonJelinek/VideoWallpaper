import Foundation
import CoreGraphics

guard CommandLine.arguments.count == 2,
      let requestedPID = Int32(CommandLine.arguments[1]),
      let windows = CGWindowListCopyWindowInfo(.optionAll, kCGNullWindowID)
        as? [[String: Any]] else {
    fputs("usage: inspect_wallpaper_windows.swift <pid>\n", stderr)
    exit(2)
}

var matches = 0
for window in windows {
    guard let ownerPID = window[kCGWindowOwnerPID as String] as? Int32,
          ownerPID == requestedPID else { continue }
    matches += 1
    let number = window[kCGWindowNumber as String] ?? "?"
    let layer = window[kCGWindowLayer as String] ?? "?"
    let onScreen = window[kCGWindowIsOnscreen as String] ?? false
    let alpha = window[kCGWindowAlpha as String] ?? "?"
    let bounds = window[kCGWindowBounds as String] ?? [:]
    print("window=\(number) layer=\(layer) onscreen=\(onScreen) alpha=\(alpha) bounds=\(bounds)")
}
print("matchingWindows=\(matches)")
if matches == 0 { exit(1) }
