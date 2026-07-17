# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 是原生 macOS 影片桌布應用程式。它不是螢幕保護程式，也不會安裝 `.saver` 檔案。

## 功能

- 使用 AppKit 與 AVFoundation，在每部顯示器的 Finder 桌面圖示下方播放影片。
- 使用兩個 `AVPlayerLayer` 淡入淡出切換影片，並以填滿方式顯示，不留黑邊。
- 可加入、選擇及移除任何內建或外部影片。移除前會要求再次確認、不會刪除原始檔案，且至少保留一個影片。
- 支援依序、隨機及單一影片循環播放；更改順序不會讓目前影片重新開始。
- 可播放或靜音影片聲音。
- 可保持螢幕喚醒 10、15、30 分鐘，1、2、5 小時，或輸入自訂時間；選單顯示剩餘時間，啟用期間頂部圖示改變，到期後自動關閉。
- 可從選單立即啟動系統目前設定的預設螢幕保護程式。
- 支援英文、簡體中文、繁體中文、德文、日文、法文及西班牙文，可從選單列立即切換。
- 預設僅顯示選單列圖示，也可選擇顯示 Dock 圖示。

本專案執行時不依賴 Godot、Blender、SceneKit、SwiftUI 或 `ScreenSaver.framework`。

## 影片素材

將 `.mp4`、`.mov` 或 `.m4v` 檔案放入 `video/`。影片會被封裝並依檔名順序播放。真正的 4K 播放需要 3840×2160 的來源影片。

## 不使用 Xcode 建置

只需安裝 Apple Command Line Tools：

```sh
./tools/build_native_video_release.sh
```

輸出位於 `dist/VideoWallpaper-0.0.1/VideoWallpaper.app`。

## 安裝

將 `VideoWallpaper.app` 拖入「應用程式」並啟動。使用選單列的鯊魚圖示管理影片、播放、聲音、螢幕喚醒時間、語言及 Dock 圖示。
