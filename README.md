# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 is a native macOS video wallpaper. It is not a screen
saver and does not install a `.saver` bundle.

## Features

- Uses AppKit and AVFoundation to place click-through video windows behind
  Finder desktop icons on every display.
- Crossfades clips with two `AVPlayerLayer` instances and aspect-fills the
  desktop without letterboxing.
- Adds, selects, and removes any bundled or external video. Removal always asks
  for confirmation, never deletes the original file, and keeps at least one
  video in the library.
- Supports in-order, random, and single-video loop playback. Changing the order
  does not restart the video currently playing.
- Plays or mutes video audio.
- Keeps the display awake for 10, 15, or 30 minutes, 1, 2, or 5 hours, or a
  custom duration. The menu shows the time remaining, the menu-bar icon changes
  while active, and the feature turns itself off when time expires.
- Starts the system’s currently selected screen saver directly from the menu.
- Offers English, Simplified Chinese, Traditional Chinese, German, Japanese,
  French, and Spanish, selectable immediately from the menu bar.
- Runs as a menu-bar application by default; its Dock icon is optional.

The repository has no runtime dependency on Godot, Blender, SceneKit, SwiftUI,
or `ScreenSaver.framework`.

## Video assets

Place `.mp4`, `.mov`, or `.m4v` files in `video/`. They are bundled and played
in filename order. True 4K playback requires a 3840×2160 source file.

## Build without Xcode

Only Apple Command Line Tools are required:

```sh
./tools/build_native_video_release.sh
```

The output is `dist/VideoWallpaper-0.0.1/VideoWallpaper.app`.

## Install

Drag `VideoWallpaper.app` to Applications and launch it. Use the menu-bar shark
icon to manage videos, playback, audio, screen-awake time, language, and the
optional Dock icon.
