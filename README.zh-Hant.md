# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

原生 macOS 影片桌布應用程式。

## 功能

- 支援多個影片、依序、隨機及單一影片循環播放。
- 可播放聲音；進入螢幕保護、鎖定或顯示器休眠時自動靜音。
- 支援定時、自訂及永久保持螢幕喚醒。
- 支援七種介面語言、可選 Dock 圖示及系統螢幕保護快捷啟動。

## 建置

```sh
./tools/build_native_video_release.sh
```

程式使用 AppKit 與 AVFoundation 編寫。

## 使用

將 `VideoWallpaper.app` 移至「應用程式」，啟動後透過選單列圖示設定。
